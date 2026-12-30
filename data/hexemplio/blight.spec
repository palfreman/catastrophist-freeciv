[spec]

; Format and options of this spec file:
options = "+Freeciv-spec-3.4-Devel-2026.Oct.03"

[info]

; Blighted Ground, left by a passing planet, in the Catastrophist ruleset
; (see make_blight_sprite.py in the project tools).

artists = "
    Catastrophist mod
"

[file]
gfx = "hexemplio/blight"

[grid_main]

x_top_left = 0
y_top_left = 0
dx = 126
dy = 64
pixel_border = 0

tiles = { "row", "column", "tag"
  0,  0, "tx.blight:0"
}
