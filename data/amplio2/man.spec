[spec]

; Format and options of this spec file:
options = "+Freeciv-spec-3.4-Devel-2026.Oct.03"

[info]

; The Man of the Catastrophist ruleset: the Warriors picture made over as
; the hero of the Garden - fair, blond and bare-chested, with a girdle of
; leaves. Made by script (make_man_sprite.py in the project tools) from the
; amplio2 Warriors, so the credit goes to its artists.

artists = "
    Fairline [GB]
    Catastrophist mod
"

[file]
gfx = "amplio2/man"

[grid_main]

x_top_left = 0
y_top_left = 0
dx = 64
dy = 48
pixel_border = 0

tiles = { "row", "column", "tag"
  0,  0, "u.man_Idle:0"
}
