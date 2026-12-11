# Meowscarada icon

`meowscarada.dmi` contains the animations named in `AnimData.xml` as lowercase
icon states. States use eight directions where supplied; single-direction source
animations retain one direction. Idle, walk, sleep, and event sleep loop; the
other animations play once. Frame durations are converted from the source's
60 Hz ticks to BYOND deciseconds.

All frames are centered in 88-by-104-pixel cells. For a standard 32-by-32 tile,
`pixel_x = -28` and `pixel_y = -36` provide a starting position; adjust as
needed for the consumer. The offset and shadow sheets contain marker data, not
visible sprite layers, and are not included in the icon.

The source animation images match the
[PMDCollab SpriteCollab Meowscarada sprites](https://github.com/PMDCollab/SpriteCollab/tree/master/sprite/0908).
Their [credits](https://github.com/PMDCollab/SpriteCollab/blob/master/sprite/0908/credits.txt)
list Discord user `585276060136898591`.
SpriteCollab's [use policy](https://github.com/PMDCollab/SpriteCollab#submission-and-use-policy)
specifies [CC BY-NC 4.0](https://creativecommons.org/licenses/by-nc/4.0/):
attribution is required and use is non-commercial.
