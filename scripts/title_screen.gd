extends Control

const GAME_SCENE_PATH := "res://intro_cutscene.tscn"
const FILLER_THEME_PATH := "res://assets/audio/Filler theme.wav"

const COL_PANEL := Color(0.020, 0.024, 0.039, 0.78)
const COL_HAIRLINE := Color(0.847, 0.886, 0.933, 0.72)
const COL_SUBLINE := Color(0.647, 0.714, 0.800, 0.35)
const COL_SELECT_BG := Color(0.647, 0.714, 0.800, 0.14)
const COL_SELECT_ACCENT := Color(0.847, 0.886, 0.933, 0.92)
const COL_TEXT_ACTIVE := Color(0.933, 0.949, 0.973, 1.0)
const COL_TEXT_IDLE := Color(0.647, 0.714, 0.800, 0.82)
const COL_SHADOW := Color(0.012, 0.016, 0.027, 0.94)

var font: Font
var se_cursor: AudioStream
var se_decision: AudioStream

var items: PackedStringArray = ["Начать игру", "Выход"]
var selected_idx: int = 0
var ui_time: float = 0.0
var starting: bool = false
var fade_alpha: float = 1.0
var _preloaded_scene: PackedScene = null
var _preloaded_theme: AudioStream = null

@onready var menu_snow: CPUParticles2D = get_node_or_null("MenuSnow")


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	if ResourceLoader.exists("res://assets/rmmv/fonts/mplus-1m-regular.ttf"):
		font = load("res://assets/rmmv/fonts/mplus-1m-regular.ttf")
	if ResourceLoader.exists("res://assets/rmmv/audio/se/Cursor1.ogg"):
		se_cursor = load("res://assets/rmmv/audio/se/Cursor1.ogg")
	if ResourceLoader.exists("res://assets/rmmv/audio/se/Decision1.ogg"):
		se_decision = load("res://assets/rmmv/audio/se/Decision1.ogg")

	ResourceLoader.load_threaded_request(GAME_SCENE_PATH)
	ResourceLoader.load_threaded_request(FILLER_THEME_PATH)

	var tw := create_tween()
	tw.tween_property(self, "fade_alpha", 0.0, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func _process(delta: float) -> void:
	ui_time += delta
	if menu_snow != null:
		menu_snow.position.x = get_rect().size.x * 0.5

	if _preloaded_scene == null and ResourceLoader.load_threaded_get_status(GAME_SCENE_PATH) == ResourceLoader.THREAD_LOAD_LOADED:
		_preloaded_scene = ResourceLoader.load_threaded_get(GAME_SCENE_PATH) as PackedScene
	if _preloaded_theme == null and ResourceLoader.load_threaded_get_status(FILLER_THEME_PATH) == ResourceLoader.THREAD_LOAD_LOADED:
		_preloaded_theme = ResourceLoader.load_threaded_get(FILLER_THEME_PATH) as AudioStream

	if starting and fade_alpha >= 0.99:
		var status := ResourceLoader.load_threaded_get_status(GAME_SCENE_PATH)
		if _preloaded_scene != null:
			if ResourceLoader.load_threaded_get_status(FILLER_THEME_PATH) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				queue_redraw()
				return
			get_tree().change_scene_to_packed(_preloaded_scene)
		elif status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			queue_redraw()
			return
		else:
			get_tree().change_scene_to_file(GAME_SCENE_PATH)
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if starting:
		return

	if event is InputEventKey and event.pressed and not event.echo:
		var key := (event as InputEventKey).keycode
		if key in [KEY_UP, KEY_W]:
			_move_selection(-1)
		elif key in [KEY_DOWN, KEY_S]:
			_move_selection(1)
		elif key in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_Z]:
			_activate_selected()
		elif key == KEY_ESCAPE:
			_play_ui(se_cursor)
			get_tree().quit()
	elif event is InputEventMouseMotion:
		var idx := _item_at_pos((event as InputEventMouseMotion).position)
		if idx != -1 and idx != selected_idx:
			selected_idx = idx
			_play_ui(se_cursor)
	elif event is InputEventMouseButton and event.pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var idx := _item_at_pos((event as InputEventMouseButton).position)
		if idx != -1:
			selected_idx = idx
			_activate_selected()


func _move_selection(step: int) -> void:
	selected_idx = (selected_idx + step + items.size()) % items.size()
	_play_ui(se_cursor)


func _activate_selected() -> void:
	_play_ui(se_decision)
	if selected_idx == 0:
		starting = true
		var tw := create_tween()
		tw.tween_property(self, "fade_alpha", 1.0, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	else:
		get_tree().quit()


func _play_ui(stream: AudioStream) -> void:
	var sm := get_node_or_null("/root/SoundManager")
	if sm != null and stream != null:
		sm.call("play_ui_sound", stream, "MenuUI")


func _menu_box_rect() -> Rect2:
	var sz := get_rect().size
	var w := 256.0
	var h := 104.0
	return Rect2(roundf((sz.x - w) * 0.5), roundf(sz.y * 0.61), w, h)


func _item_rect(i: int) -> Rect2:
	var box := _menu_box_rect()
	var row_h := 38.0
	var top_pad := 14.0
	return Rect2(box.position.x + 12.0, box.position.y + top_pad + float(i) * row_h, box.size.x - 24.0, row_h)


func _item_at_pos(pos: Vector2) -> int:
	for i in range(items.size()):
		if _item_rect(i).has_point(pos):
			return i
	return -1


func _draw() -> void:
	var sz := get_rect().size
	var f := font if font != null else ThemeDB.fallback_font

	var title := "Allegro"
	var title_size := 64
	var title_y := roundf(sz.y * 0.34)
	for off in [Vector2(-1.5, 1.5), Vector2(2.0, 2.0), Vector2(3.5, 4.5)]:
		draw_string(f, Vector2(off.x, title_y + off.y), title, HORIZONTAL_ALIGNMENT_CENTER, sz.x, title_size, COL_SHADOW)
	draw_string(f, Vector2(0.0, title_y), title, HORIZONTAL_ALIGNMENT_CENTER, sz.x, title_size, COL_TEXT_ACTIVE)

	# Smoked diary menu panel framed by top/bottom hairlines (no RMMV windowskin)
	var box := _menu_box_rect()
	draw_rect(Rect2(box.position + Vector2(0.0, 6.0), box.size), Color(0.01, 0.014, 0.024, 0.55))
	draw_rect(box, COL_PANEL)
	draw_line(box.position, Vector2(box.end.x, box.position.y), COL_HAIRLINE, 1.0)
	draw_line(Vector2(box.position.x, box.end.y), box.end, COL_SUBLINE, 1.0)

	var sel_r := _item_rect(selected_idx)
	var pulse := 0.72 + 0.28 * sin(ui_time * 4.6)
	draw_rect(sel_r, COL_SELECT_BG)
	draw_rect(
		Rect2(sel_r.position.x, sel_r.position.y + 6.0, 2.0, sel_r.size.y - 12.0),
		Color(COL_SELECT_ACCENT.r, COL_SELECT_ACCENT.g, COL_SELECT_ACCENT.b, pulse)
	)
	draw_rect(
		Rect2(sel_r.end.x - 2.0, sel_r.position.y + 6.0, 2.0, sel_r.size.y - 12.0),
		Color(COL_SELECT_ACCENT.r, COL_SELECT_ACCENT.g, COL_SELECT_ACCENT.b, pulse)
	)

	for i in range(items.size()):
		var ir := _item_rect(i)
		var text_col := COL_TEXT_ACTIVE if i == selected_idx else COL_TEXT_IDLE
		var baseline_y := ir.position.y + ir.size.y * 0.68
		draw_string(f, Vector2(ir.position.x + 1.5, baseline_y + 1.5), items[i], HORIZONTAL_ALIGNMENT_CENTER, ir.size.x, 22, COL_SHADOW)
		draw_string(f, Vector2(ir.position.x, baseline_y), items[i], HORIZONTAL_ALIGNMENT_CENTER, ir.size.x, 22, text_col)

	if fade_alpha > 0.01:
		draw_rect(Rect2(Vector2.ZERO, sz), Color(0.025, 0.025, 0.035, clampf(fade_alpha, 0.0, 1.0)))
		if starting and fade_alpha > 0.85:
			var status := ResourceLoader.load_threaded_get_status(GAME_SCENE_PATH)
			if status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				draw_string(f, Vector2(0.0, sz.y - 42.0), "Загрузка...", HORIZONTAL_ALIGNMENT_CENTER, sz.x, 18, COL_TEXT_IDLE)
