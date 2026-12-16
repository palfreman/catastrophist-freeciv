[spec]

; Format and options of this spec file:
options = "+Freeciv-spec-3.4-Devel-2026.Oct.03"

[info]

; The Women of the Catastrophist ruleset: a woman of the Garden with her
; child. Drawn by script (see make_woman_sprite.py in the project tools).

artists = "
    Catastrophist mod
"

[file]
gfx = "amplio2/woman"

[grid_main]

x_top_left = 0
y_top_left = 0
dx = 64
dy = 48
pixel_border = 0

tiles = { "row", "column", "tag"
  0,  0, "u.woman_Idle:0"
}
