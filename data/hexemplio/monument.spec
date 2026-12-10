[spec]

; Format and options of this spec file:
options = "+Freeciv-spec-3.4-Devel-2026.Oct.03"

[info]

; The Hill-Top Monument of the Catastrophist ruleset: a ruined stack of
; gritstone, vaguely a man (see make_monument_sprite.py in the project tools).

artists = "
    Catastrophist mod
"

[file]
gfx = "hexemplio/monument"

[grid_main]

x_top_left = 0
y_top_left = 0
dx = 126
dy = 96
pixel_border = 0

tiles = { "row", "column", "tag"
  0,  0, "extra.monument_mg:0"
}
