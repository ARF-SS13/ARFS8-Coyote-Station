import tempfile
import unittest
from pathlib import Path

from PIL import Image

from tools.dmi import Dmi
from tools.pmd_dmi.converter import ConversionError, convert


class ConverterTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.folder = Path(self.temp.name)
        self.output = self.folder / "result.dmi"
        self.addCleanup(self.temp.cleanup)

    def write_xml(self, animations):
        (self.folder / "AnimData.xml").write_text(f"<AnimData><Anims>{animations}</Anims></AnimData>", encoding="utf-8")

    def test_directions_timing_aliases_and_single_direction(self):
        self.write_xml("""
          <Anim><Name>Walk</Name><FrameWidth>2</FrameWidth><FrameHeight>2</FrameHeight>
            <Durations><Duration>6</Duration><Duration>9</Duration></Durations></Anim>
          <Anim><Name>Strike</Name><CopyOf>Walk</CopyOf></Anim>
          <Anim><Name>Sleep</Name><FrameWidth>4</FrameWidth><FrameHeight>2</FrameHeight>
            <Durations><Duration>30</Duration><Duration>12</Duration></Durations></Anim>
        """)
        sheet = Image.new("RGBA", (4, 16))
        for row in range(8):
            for frame in range(2):
                for y in range(2):
                    for x in range(2):
                        sheet.putpixel((frame * 2 + x, row * 2 + y), (row + 1, frame + 1, 25, 255))
        sheet.save(self.folder / "Walk-Anim.png")
        Image.new("RGBA", (8, 2), (70, 80, 90, 255)).save(self.folder / "Sleep-Anim.png")

        result = convert(self.folder, self.output)
        self.assertEqual((result.width, result.height, result.states, result.directional_frames), (4, 2, 3, 34))
        dmi = Dmi.from_file(self.output)
        self.assertEqual([state.name for state in dmi.states], ["walk", "strike", "sleep"])
        walk, strike, sleep = dmi.states
        self.assertEqual((walk.dirs, walk.framecount, walk.delays, walk.loop), (8, 2, [1, 1.5], 0))
        self.assertEqual((strike.dirs, strike.framecount, strike.delays, strike.loop), (8, 2, [1, 1.5], 1))
        self.assertEqual((sleep.dirs, sleep.framecount, sleep.delays, sleep.loop), (1, 2, [5, 2], 0))
        for frame in range(2):
            for direction, row in enumerate((0, 4, 2, 6, 1, 7, 3, 5)):
                index = frame * 8 + direction
                self.assertEqual(walk.frames[index].getpixel((1, 0)), (row + 1, frame + 1, 25, 255))
                self.assertEqual(walk.frames[index].getpixel((0, 0)), (0, 0, 0, 0))
                self.assertEqual(walk.frames[index].tobytes(), strike.frames[index].tobytes())

    def test_failure_does_not_replace_existing_output(self):
        self.write_xml("""
          <Anim><Name>Walk</Name><FrameWidth>2</FrameWidth><FrameHeight>2</FrameHeight>
            <Durations><Duration>6</Duration></Durations></Anim>
        """)
        self.output.write_bytes(b"existing")
        Image.new("RGBA", (3, 2)).save(self.folder / "Walk-Anim.png")
        with self.assertRaisesRegex(ConversionError, "expected 2x2 or 2x16"):
            convert(self.folder, self.output)
        self.assertEqual(self.output.read_bytes(), b"existing")

    def test_invalid_animation_data(self):
        cases = [
            ("<Anim><Name>../bad</Name></Anim>", "Invalid animation name"),
            ("<Anim><Name>A</Name><CopyOf>B</CopyOf></Anim>", "copy target"),
            ("<Anim><Name>A</Name><CopyOf>B</CopyOf></Anim><Anim><Name>B</Name><CopyOf>A</CopyOf></Anim>", "copy cycle"),
            ("<Anim><Name>A</Name></Anim><Anim><Name>a</Name></Anim>", "Duplicate"),
            ("<Anim><Name>A</Name><FrameWidth>3</FrameWidth><FrameHeight>2</FrameHeight><Durations><Duration>6</Duration></Durations></Anim>", "positive even"),
            ("<Anim><Name>A</Name><FrameWidth>2</FrameWidth><FrameHeight>2</FrameHeight><Durations><Duration>0</Duration></Durations></Anim>", "positive frame duration"),
        ]
        for data, message in cases:
            with self.subTest(message=message):
                self.write_xml(data)
                with self.assertRaisesRegex(ConversionError, message):
                    convert(self.folder, self.output)
                self.assertFalse(self.output.exists())

    def test_missing_and_invalid_files(self):
        with self.assertRaisesRegex(ConversionError, "Cannot read"):
            convert(self.folder, self.output)
        self.write_xml("<Anim><Name>A</Name><FrameWidth>2</FrameWidth><FrameHeight>2</FrameHeight><Durations><Duration>1</Duration></Durations></Anim>")
        with self.assertRaisesRegex(ConversionError, "Cannot read"):
            convert(self.folder, self.output)
        with self.assertRaisesRegex(ConversionError, "must end in .dmi"):
            convert(self.folder, self.folder / "result.png")


if __name__ == "__main__":
    unittest.main()
