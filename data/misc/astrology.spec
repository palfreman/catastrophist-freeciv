[spec]

; Format and options of this spec file:
options = "+Freeciv-spec-3.4-Devel-2026.Oct.03"

[info]

; The Astrology tech of the Catastrophist ruleset: the zodiac sign of
; Aquarius (see make_astrology_icon.py in the project tools).

artists = "
    Catastrophist mod
"

[file]
gfx = "misc/astrology"

[grid_main]

x_top_left = 0
y_top_left = 0
dx = 48
dy = 48
pixel_border = 0

tiles = { "row", "column", "tag"
  0,  0, "a.astrology"
}
