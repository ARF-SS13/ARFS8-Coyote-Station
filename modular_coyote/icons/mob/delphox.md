# Delphox icon

`delphox.dmi` contains the source animations as lowercase icon states: `walk`,
`attack`, `strike`, `twirl`, `shoot`, `sleep`, `hurt`, `idle`, `swing`,
`double`, `hop`, `charge`, and `rotate`. `strike` duplicates `attack` and
`twirl` duplicates `rotate`, as specified by `AnimData.xml`. All states have
eight directions except `sleep`, which has one. Idle, walk, and sleep loop;
the other animations play once. Frame durations are converted from the
source's 60 Hz ticks to BYOND deciseconds.

All frames are centered in 80-by-96-pixel cells to preserve their relative
positions and avoid clipping the larger animations. For a standard 32-by-32
tile, `pixel_x = -24` and `pixel_y = -40` place the sprite's typical ground
anchor near the bottom center of the tile; adjust as needed for the consumer.
The offset and shadow sheets contain marker data, not visible sprite layers,
and are not included in the icon.

The source animation images match the
[PMDCollab SpriteCollab Delphox sprites](https://github.com/PMDCollab/SpriteCollab/tree/master/sprite/0655).
Their [credits](https://github.com/PMDCollab/SpriteCollab/blob/master/sprite/0655/credits.txt)
list JHONY_REX and Discord user `356635814668664832`. SpriteCollab's
[use policy](https://github.com/PMDCollab/SpriteCollab#submission-and-use-policy)
specifies [CC BY-NC 4.0](https://creativecommons.org/licenses/by-nc/4.0/):
attribution is required and use is non-commercial.
