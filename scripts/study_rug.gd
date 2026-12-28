@tool
extends Node2D

# Woven diamonds on a 120 x 68 px field. Draw once, at world pixel resolution.
const INK := Color("#39202a")
const WOOL := Color("#87353a")
const GOLD := Color("#d3a568")
const THREAD := Color("#b3614c")

func _diamond(center: Vector2i, radius: int, color: Color) -> void:
	for y in range(-radius, radius + 1):
		var dx := (radius - absi(y)) * 2
		draw_rect(Rect2(center.x - dx, center.y + y, dx * 2 + 1, 1), color)

func _draw() -> void:
	draw_rect(Rect2(-2, 1, 125, 70), Color(0.05, 0.02, 0.08, 0.4))
	for x in [-3, 121]:
		for y in range(2, 67, 2):
			draw_rect(Rect2(x, y, 3, 1), GOLD if y % 4 else THREAD)
	var borders := {0: INK, 1: GOLD, 2: WOOL, 4: INK, 8: THREAD, 9: GOLD, 10: INK, 11: WOOL}
	for inset in borders:
		draw_rect(Rect2(0, 0, 121, 69).grow(-inset), borders[inset])
	for x in range(6, 116, 6):
		for y in [6, 62]:
			_diamond(Vector2i(x, y), 1, GOLD if x % 12 else THREAD)
	for x in [6, 114]:
		for y in range(10, 60, 4):
			draw_rect(Rect2(x - 1, y, 3, 1), THREAD)
	for x in [27, 93]:
		var bud := Vector2i(x, 34)
		_diamond(bud, 6, INK)
		_diamond(bud, 5, THREAD)
		_diamond(bud, 3, WOOL)
		_diamond(bud, 1, GOLD)
	var center := Vector2i(60, 34)
	_diamond(center, 16, THREAD)
	_diamond(center, 15, INK)
	_diamond(center, 13, GOLD)
	_diamond(center, 12, WOOL)
	_diamond(center, 9, INK)
	for d in [Vector2i(-8, 0), Vector2i(8, 0), Vector2i(0, -4), Vector2i(0, 4)]:
		_diamond(center + d, 2, THREAD)
	_diamond(center, 2, GOLD)
	for x in [17, 35, 85, 103]:
		for y in [17, 51]:
			_diamond(Vector2i(x, y), 2, THREAD)
			_diamond(Vector2i(x, y), 1, INK)
