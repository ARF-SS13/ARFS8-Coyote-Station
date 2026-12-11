"""Convert PMD sprite sheets to a BYOND DMI."""

import os
import re
import tempfile
import xml.etree.ElementTree as ET
from dataclasses import dataclass
from pathlib import Path

from PIL import Image

from tools.dmi import Dmi

SOURCE_ROWS = (0, 4, 2, 6, 1, 7, 3, 5)
LOOPING_STATES = frozenset({"walk", "idle", "sleep", "eventsleep", "float"})
SAFE_NAME = re.compile(r"[A-Za-z0-9_]+")


class ConversionError(ValueError):
    """The sprite folder does not describe a supported animation set."""


@dataclass(frozen=True)
class Animation:
    name: str
    width: int
    height: int
    durations: tuple[int, ...]
    source_name: str


@dataclass(frozen=True)
class ConversionResult:
    width: int
    height: int
    states: int
    directional_frames: int


def read_animations(folder: Path) -> list[Animation]:
    xml_path = folder / "AnimData.xml"
    try:
        root = ET.parse(xml_path).getroot()
    except (OSError, ET.ParseError) as error:
        raise ConversionError(f"Cannot read {xml_path}: {error}") from error
    if root.tag != "AnimData":
        raise ConversionError(f"{xml_path}: expected an AnimData root element.")
    entries = root.findall("Anims/Anim")
    if not entries:
        raise ConversionError(f"{xml_path}: no animations found.")
    by_name: dict[str, ET.Element] = {}
    for entry in entries:
        name = (entry.findtext("Name") or "").strip()
        if not SAFE_NAME.fullmatch(name):
            raise ConversionError(f"Invalid animation name: {name!r}. Use letters, numbers, and underscores.")
        if name.lower() in by_name:
            raise ConversionError(f"Duplicate animation state: {name}.")
        by_name[name.lower()] = entry

    def resolve(name: str, seen: set[str]) -> tuple[str, ET.Element]:
        key = name.lower()
        if key in seen:
            raise ConversionError(f"Animation copy cycle involving {name}.")
        entry = by_name.get(key)
        if entry is None:
            raise ConversionError(f"Animation copy target does not exist: {name}.")
        copy = entry.findtext("CopyOf")
        if copy is not None:
            target = copy.strip()
            if not target:
                raise ConversionError(f"Animation {name} has an empty CopyOf.")
            return resolve(target, seen | {key})
        return (entry.findtext("Name") or "").strip(), entry

    result = []
    for key, entry in by_name.items():
        name = (entry.findtext("Name") or "").strip()
        source_name, source = resolve(name, set())
        try:
            width = int(source.findtext("FrameWidth") or "")
            height = int(source.findtext("FrameHeight") or "")
            durations = tuple(int(item.text or "") for item in source.findall("Durations/Duration"))
        except ValueError as error:
            raise ConversionError(f"{name}: frame dimensions and durations must be integers.") from error
        if width <= 0 or height <= 0 or width % 2 or height % 2:
            raise ConversionError(f"{name}: frame dimensions must be positive even numbers.")
        if not durations or any(duration <= 0 for duration in durations):
            raise ConversionError(f"{name}: at least one positive frame duration is required.")
        result.append(Animation(key, width, height, durations, source_name))
    return result


def convert(folder: Path, destination: Path) -> ConversionResult:
    folder = Path(folder)
    destination = Path(destination)
    if not folder.is_dir():
        raise ConversionError(f"Sprite folder does not exist: {folder}")
    if destination.suffix.lower() != ".dmi":
        raise ConversionError("Output filename must end in .dmi.")
    if not destination.parent.is_dir():
        raise ConversionError(f"Output folder does not exist: {destination.parent}")
    animations = read_animations(folder)
    width = max(animation.width for animation in animations)
    height = max(animation.height for animation in animations)
    dmi = Dmi(width, height)
    total = 0
    for animation in animations:
        sheet_path = folder / f"{animation.source_name}-Anim.png"
        try:
            with Image.open(sheet_path) as source:
                source.load()
                sheet = source.convert("RGBA")
        except (OSError, ValueError) as error:
            raise ConversionError(f"Cannot read {sheet_path}: {error}") from error
        expected_width = animation.width * len(animation.durations)
        if sheet.width != expected_width or sheet.height not in (animation.height, animation.height * 8):
            raise ConversionError(
                f"{animation.name}: {sheet_path.name} is {sheet.width}x{sheet.height}; "
                f"expected {expected_width}x{animation.height} or "
                f"{expected_width}x{animation.height * 8}."
            )
        directions = sheet.height // animation.height
        state = dmi.state(animation.name, dirs=directions, loop=0 if animation.name in LOOPING_STATES else 1)
        state.delays = [round(duration / 6, 6) for duration in animation.durations]
        for frame in range(len(animation.durations)):
            for row in SOURCE_ROWS if directions == 8 else (0,):
                left, top = frame * animation.width, row * animation.height
                tile = Image.new("RGBA", (width, height))
                tile.paste(
                    sheet.crop((left, top, left + animation.width, top + animation.height)),
                    ((width - animation.width) // 2, (height - animation.height) // 2),
                )
                state.frames.append(tile)
                total += 1
        sheet.close()

    temporary = None
    try:
        with tempfile.NamedTemporaryFile(prefix=".pmd-dmi-", suffix=".tmp", dir=destination.parent, delete=False) as file:
            temporary = Path(file.name)
        dmi.to_file(temporary)
        os.replace(temporary, destination)
    finally:
        if temporary is not None and temporary.exists():
            temporary.unlink()
    return ConversionResult(width, height, len(animations), total)
