[spec]

; Format and options of this spec file:
options = "+Freeciv-spec-3.4-Devel-2026.Oct.03"

[info]

; The Horse of the Catastrophist ruleset: the amplio2 Horsemen with the
; rider taken away (see make_horse_sprite.py in the project tools), so the
; credit goes to its artist.

artists = "
    Fairline [GB]
    Catastrophist mod
"

[file]
gfx = "amplio2/horse"

[grid_main]

x_top_left = 0
y_top_left = 0
dx = 64
dy = 48
pixel_border = 0

tiles = { "row", "column", "tag"
  0,  0, "u.horse_Idle:0"
}
