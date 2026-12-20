[spec]

; Format and options of this spec file:
options = "+Freeciv-spec-3.4-Devel-2026.Oct.03"

[info]

; The Sabre-tooth Tiger of the Catastrophist ruleset: the amplio2 tiger
; with sabre fangs added by script (see make_sabre_tiger_sprite.py in the
; project tools).

artists = "
    Catastrophist mod
"

[file]
gfx = "amplio2/sabre_tiger"

[grid_main]

x_top_left = 0
y_top_left = 0
dx = 64
dy = 48
pixel_border = 0

tiles = { "row", "column", "tag"
  0,  0, "u.sabre_tiger_Idle:0"
}
