[spec]

; Format and options of this spec file:
options = "+Freeciv-spec-3.4-Devel-2026.Oct.03"

[info]

; The Ark extra of the Catastrophist ruleset:
; the half-built Ark on blocks (see make_ark_building_sprite.py in the project tools).

artists = "
    Catastrophist mod
"

[file]
gfx = "hexemplio/ark_building"

[grid_main]

x_top_left = 0
y_top_left = 0
dx = 126
dy = 96
pixel_border = 0

tiles = { "row", "column", "tag"
  0,  0, "extra.ark_building_mg:0"
}
