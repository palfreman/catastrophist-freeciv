[spec]

; Format and options of this spec file:
options = "+Freeciv-spec-3.4-Devel-2026.Oct.03"

[info]

; The Prophet of the Catastrophist ruleset, a wild man of the wilderness (see
; make_prophet_sprite.py in the project tools).

artists = "
    Catastrophist mod
"

[file]
gfx = "amplio2/prophet"

[grid_main]

x_top_left = 0
y_top_left = 0
dx = 64
dy = 48
pixel_border = 0

tiles = { "row", "column", "tag"
  0,  0, "u.prophet_Idle:0"
}
