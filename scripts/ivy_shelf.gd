@tool
extends Node2D

# Small wall shelf. Each letter is one source pixel.
const PALETTE := {
	"#": Color("#241d21"), "b": Color("#604334"), "w": Color("#ae774a"),
	"r": Color("#9b3733"), "y": Color("#dfb977"), "p": Color("#ad684d"),
	"s": Color("#33443d"), "g": Color("#608258"), "l": Color("#a2b267"),
	"u": Color("#4b6372")
}
const PIXELS := [
	"       lg      lg",
	"   lgg ggs  lggs",
	"    sgss g ggs",
	"      sgsgsg  lgg",
	"   lggggsgsggggs",
	"  ggssgsssgss",
	"  s   #ywwww#",
	" gsg  #ppppb#",
	" ggs   #ppb#  ##  ##",
	"  s    #ppb# #rr##uu#",
	"  g    #ppb# #ry##uy#",
	" sgg   #pbp# #rr##uu#",
	" gs    ##### #rb##ub#",
	"  s ##################",
	"  g #wwwwwwwwwwwwwwww#",
	"ggs #bbbbbbbbbbbbbbbb#",
	" sg ##################",
	"  s   #b#        #b#",
	"  gg  ##         ##",
	" gs",
	" s",
	" gg",
	" sg"
]

func _draw() -> void:
	for y in PIXELS.size():
		var row: String = PIXELS[y]
		for x in row.length():
			if row[x] != " ":
				draw_rect(Rect2(x, y, 1, 1), PALETTE[row[x]])
