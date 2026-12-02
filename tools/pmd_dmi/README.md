# PMD Sprite to DMI

hi, dan here, this thing was entirely vibecoded by copilot, so beware! it works for what it does, but i dont know how it works! have fun!

i swear the exe is probably safe!

The Windows executable runs independently of Python and the repository. Select
a folder containing `AnimData.xml` and its `*-Anim.png` sheets, choose an
output file, and select **Convert**. Existing output requires confirmation.
Invalid inputs are reported without replacing the existing output.

The converter preserves XML animation names as lowercase states, including
`CopyOf` aliases. It maps PMD's eight directions to BYOND order, preserves
single-direction sheets, converts durations from 60 Hz ticks to BYOND
deciseconds, and centers each source frame in a shared cell sized to the
largest animation. Idle, walk, sleep, event sleep, and float loop; other
animations play once. Offset and shadow sheets contain markers, not sprite
layers, and are not rendered. The icon size and suggested centering may require
adjustment in game. Original assets and their credits are not modified; users
are responsible for complying with their source assets' licenses.

To run from this repository with Python 3.11 or newer:

```powershell
py -3.11 -m pip install -r tools\pmd_dmi\requirements.txt
py -3.11 -m tools.pmd_dmi.app
```

To build a Windows executable from the repository root:

```powershell
py -3.11 -m PyInstaller --noconfirm --clean --onefile --windowed --name PMD-to-DMI --paths . tools\pmd_dmi\app.py
```

The executable appears in `dist\PMD-to-DMI.exe`. Build on Windows; the bundled
program does not require the project or a separate Python installation.
