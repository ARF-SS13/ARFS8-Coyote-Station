# Floragato icon

`floragato.dmi` contains the animations named in `AnimData.xml` as lowercase
icon states. `slice` duplicates `attack` and `spattack` duplicates `rearup`,
as specified by the source. States use eight directions where supplied;
single-direction source animations retain one direction. Idle, walk, and sleep
loop; the other animations play once. Frame durations are converted from the
source's 60 Hz ticks to BYOND deciseconds.

All frames are centered in 80-by-88-pixel cells. For a standard 32-by-32 tile,
`pixel_x = -24` and `pixel_y = -28` provide a starting position; adjust as
needed for the consumer. The offset and shadow sheets contain marker data, not
visible sprite layers, and are not included in the icon.

The source animation images match the
[PMDCollab SpriteCollab Floragato sprites](https://github.com/PMDCollab/SpriteCollab/tree/master/sprite/0907).
Their [credits](https://github.com/PMDCollab/SpriteCollab/blob/master/sprite/0907/credits.txt)
list Discord users `215638650434617345` and `229131140903075840`.
SpriteCollab's [use policy](https://github.com/PMDCollab/SpriteCollab#submission-and-use-policy)
specifies [CC BY-NC 4.0](https://creativecommons.org/licenses/by-nc/4.0/):
attribution is required and use is non-commercial.
