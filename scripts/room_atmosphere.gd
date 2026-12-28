extends Node2D

const FILLER_THEME_PATH := "res://assets/audio/Filler theme.wav"
const SWITCH_SE_PATH := "res://assets/rmmv/audio/se/Cursor1.ogg"
const INTERACTION_BOX_SCRIPT := preload("res://scripts/interaction_box.gd")
const FURN_ATLAS_PATH := "res://assets/tilesets/house_furniture_atlas.png"

@onready var window_light: PointLight2D = get_node_or_null("WindowNightLight")
@onready var morning_window_light: PointLight2D = get_node_or_null("WindowMorningLight")
@onready var window_god_rays: ColorRect = get_node_or_null("WindowGodRays")
@onready var hallway_warm_light: PointLight2D = get_node_or_null("HallwayWarmLight")
@onready var kitchen_light: PointLight2D = get_node_or_null("KitchenLight")
@onready var entry_light: PointLight2D = get_node_or_null("EntryLight")
@onready var piano_light: PointLight2D = get_node_or_null("PianoScoreLight")
@onready var desk: Node2D = get_node_or_null("YSort/SimpleDesk") if has_node("YSort/SimpleDesk") else get_node_or_null("YSort/ComposerDesk")
@onready var lamp_cone: ColorRect = get_node_or_null("YSort/ComposerDesk/LampLightCone")
@onready var lamp_bounce: PointLight2D = desk.get_node_or_null("LampBounce") if desk else null
@onready var window_bounce: PointLight2D = get_node_or_null("WindowBounce")
@onready var projection: ColorRect = get_node_or_null("WindowProjection")
@onready var desk_lamp_light: PointLight2D = _find_first_light([
	"YSort/SimpleDesk/DeskLampLight",
	"YSort/ComposerDesk/DeskLampLight",
])
@onready var desk_lamp_halo: PointLight2D = _find_first_light([
	"YSort/SimpleDesk/DeskLampCoreHalo",
	"YSort/ComposerDesk/DeskLampCoreHalo",
])
@onready var laptop_glow: PointLight2D = get_node_or_null("YSort/ComposerDesk/LaptopScreenGlow")
@onready var simple_laptop_glow: PointLight2D = get_node_or_null("YSort/SimpleDesk/LaptopScreenGlow")
@onready var hero_player: Node2D = get_node_or_null("YSort/Player") as Node2D
@onready var fade_overlay: ColorRect = get_node_or_null("TransitionLayer/FadeOverlay")
@onready var film_effect: ColorRect = get_node_or_null("AtmosphereLayer/FilmEffect")

var _time: float = 0.0
var desk_lamp_on: bool = true
var _lamp_blend: float = 1.0
var _switch_se: AudioStream = null
var _base_ray_color: Color = Color(0.66, 0.78, 0.90, 0.115)
var _base_vhs_strength: float = 0.10
var _vhs_tween: Tween = null
var _interaction_box: Control = null
var _furn_atlas_tex: Texture2D = null


func _find_first_light(paths: Array[String]) -> PointLight2D:
	for p in paths:
		var n := get_node_or_null(p) as PointLight2D
		if n != null:
			return n
	return null


func _ready() -> void:
	if ResourceLoader.exists(SWITCH_SE_PATH):
		_switch_se = load(SWITCH_SE_PATH) as AudioStream
	if ResourceLoader.exists(FURN_ATLAS_PATH):
		_furn_atlas_tex = load(FURN_ATLAS_PATH) as Texture2D

	var ui_layer := CanvasLayer.new()
	ui_layer.name = "InteractionLayer"
	ui_layer.layer = 9
	add_child(ui_layer)
	_interaction_box = INTERACTION_BOX_SCRIPT.new()
	_interaction_box.name = "InteractionBox"
	_interaction_box.connect("closed", Callable(self, "_on_interaction_closed"))
	ui_layer.add_child(_interaction_box)

	if window_god_rays != null and window_god_rays.material is ShaderMaterial:
		var c = (window_god_rays.material as ShaderMaterial).get_shader_parameter("ray_color")
		if c is Color:
			_base_ray_color = c
	if film_effect != null and film_effect.material is ShaderMaterial:
		var v = (film_effect.material as ShaderMaterial).get_shader_parameter("vhs_strength")
		if v is float:
			_base_vhs_strength = v

	if morning_window_light != null and ResourceLoader.exists(FILLER_THEME_PATH):
		var filler_stream := load(FILLER_THEME_PATH) as AudioStream
		if filler_stream is AudioStreamWAV:
			var wav := filler_stream as AudioStreamWAV
			wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
			wav.loop_begin = 0
			if wav.loop_end <= 0:
				wav.loop_end = int(round(wav.get_length() * float(wav.mix_rate)))
		var sm: Node = get_node_or_null("/root/SoundManager")
		if filler_stream != null and sm != null:
			if not bool(sm.call("is_music_playing", filler_stream)):
				sm.call("play_music_at_volume", filler_stream, -5.0, 4.0, "Music")

	if fade_overlay != null:
		_run_scene_intro()


func _on_interaction_closed() -> void:
	if hero_player != null:
		hero_player.set("can_move", true)


func trigger_vhs_flash(duration: float = 1.4, peak: float = 0.82) -> void:
	if film_effect == null or not (film_effect.material is ShaderMaterial):
		return
	var mat := film_effect.material as ShaderMaterial
	if _vhs_tween != null and _vhs_tween.is_valid():
		_vhs_tween.kill()
	mat.set_shader_parameter("vhs_strength", peak)
	_vhs_tween = create_tween()
	_vhs_tween.tween_interval(maxf(0.15, duration * 0.45))
	_vhs_tween.tween_method(
		func(val: float) -> void: mat.set_shader_parameter("vhs_strength", val),
		peak,
		_base_vhs_strength,
		maxf(0.2, duration * 0.55)
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func _unhandled_input(event: InputEvent) -> void:
	if _interaction_box != null and bool(_interaction_box.call("is_open")):
		if event is InputEventKey and event.pressed and not event.echo:
			var k := (event as InputEventKey).keycode
			if k in [KEY_E, KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_Z, KEY_ESCAPE]:
				_interaction_box.call("advance_or_close")
				get_viewport().set_input_as_handled()
		elif event is InputEventMouseButton and event.pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			_interaction_box.call("advance_or_close")
			get_viewport().set_input_as_handled()
		return

	if hero_player == null or not hero_player.get("can_move"):
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var key := (event as InputEventKey).keycode
		if key == KEY_F and desk_lamp_light and _prop_distance(desk).length() <= 38.0:
			desk_lamp_on = not desk_lamp_on
			var sm := get_node_or_null("/root/SoundManager")
			if sm != null and _switch_se != null:
				sm.call("play_ui_sound", _switch_se)
			get_viewport().set_input_as_handled()
		elif key in [KEY_E, KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_Z]:
			_try_inspect_nearby()


# Measure reach from the feet to the nearest point of each prop's footprint.
func _prop_distance(prop: Node2D) -> Vector2:
	if prop == null:
		return Vector2.INF
	var hitbox := prop.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if hitbox and hitbox.shape is RectangleShape2D:
		var half := (hitbox.shape as RectangleShape2D).size * 0.5
		var point := hitbox.to_local(hero_player.global_position).clamp(-half, half)
		return hitbox.to_global(point) - hero_player.global_position
	return prop.global_position - hero_player.global_position


func _nearby() -> String:
	var facing: Vector2 = [Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT, Vector2.UP][hero_player.get("facing_row")]
	var props := {
		"window": get_node_or_null("WindowReach"),
		"bed": get_node_or_null("YSort/SingleBed"),
		"desk": desk,
		"piano": get_node_or_null("YSort/UprightPiano"),
		"kitchen": get_node_or_null("YSort/KitchenWallUnit"),
		"table": get_node_or_null("YSort/KitchenTable"),
		"drafts": get_node_or_null("Details/Drafts/Reach"),
	}
	var best := ""
	var best_score := INF
	for id in props:
		var offset := _prop_distance(props[id])
		if offset.length() > 32.0:
			continue
		var score := offset.length() - 13.0 * facing.dot(offset.normalized())
		if score < best_score:
			best_score = score
			best = id
	return best


func _try_inspect_nearby() -> void:
	if hero_player == null or _interaction_box == null:
		return
	var target := _nearby()
	if target.is_empty():
		return
	get_viewport().set_input_as_handled()
	hero_player.set("can_move", false)
	if target == "piano":
		_interaction_box.call("open_interaction", "ПИАНИНО",
			PackedStringArray(["Среднее ми западает.\nЕсли сыграть тихо, сосед за стеной не проснётся."]),
			"res://assets/interactions/piano.png", _furn_atlas_tex, Rect2(256, 0, 64, 64))
		return
	if target == "drafts":
		_interaction_box.call("open_interaction", "ПАРТИЯ ВИОЛОНЧЕЛИ",
			PackedStringArray(["На полях моим почерком выведено «дать ей договорить».\nА я опять вписал сюда рояль."]),
			"res://assets/interactions/drafts.png", preload("res://assets/tilesets/house_props_atlas.png"), Rect2(0, 32, 32, 32))
		return
	if target == "bed":
		var bed_img := "res://assets/interactions/bed.png" if ResourceLoader.exists("res://assets/interactions/bed.png") else "res://assets/title/bed_intro_bg.png"
		var bed_crop := Rect2() if ResourceLoader.exists("res://assets/interactions/bed.png") else Rect2(56, 6, 196, 174)
		_interaction_box.call(
			"open_interaction",
			"КРОВАТЬ",
			PackedStringArray(["Простыня ещё хранит тепло.\nЛожиться обратно уже нет смысла."]),
			bed_img,
			_furn_atlas_tex,
			Rect2(0, 0, 64, 96),
			bed_crop
		)
		return

	if target == "desk":
		var lamp_text := "Лампа еле слышно гудит." if desk_lamp_on else "В темноте едва видны карандашные пометки."
		_interaction_box.call(
			"open_interaction",
			"РАБОЧИЙ СТОЛ",
			PackedStringArray(["Черновик трио обрывается на середине такта.\n" + lamp_text]),
			"res://assets/interactions/desk.png",
			_furn_atlas_tex,
			Rect2(64, 0, 96, 64)
		)
		return

	if target == "window":
		var view := "За мутным стеклом медленно оседает утренний снег.\nСемь утра — весь дом ещё спит." if morning_window_light else "В окне напротив погас свет.\nВ общежитии я, кажется, засыпаю последним."
		_interaction_box.call(
			"open_interaction",
			"ОКНО",
			PackedStringArray([view]),
			"res://assets/interactions/window.png",
			null,
			Rect2()
		)
		return

	if target == "kitchen":
		_interaction_box.call(
			"open_interaction",
			"КУХНЯ",
			PackedStringArray(["Жестяной чайник на столешнице давно остыл.\nПахнет сухим деревом и вчерашним чаем."]),
			"res://assets/interactions/kitchen_unit.png",
			_furn_atlas_tex,
			Rect2(0, 96, 96, 96)
		)
		return

	if target == "table":
		_interaction_box.call(
			"open_interaction",
			"ОБЕДЕННЫЙ СТОЛ",
			PackedStringArray(["На льняной дорожке стоит глиняный заварник и две чашки."]),
			"res://assets/interactions/kitchen_table.png",
			_furn_atlas_tex,
			Rect2(192, 128, 64, 64)
		)
		return


func _run_scene_intro() -> void:
	if hero_player != null:
		hero_player.set("can_move", false)
	# Wait 2 frames so shaders and lighting finish compiling before fading in.
	await get_tree().process_frame
	if not is_inside_tree():
		return
	await get_tree().process_frame
	if not is_inside_tree():
		return
	var tw := create_tween()
	tw.tween_property(fade_overlay, "modulate:a", 0.0, 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await tw.finished
	if not is_inside_tree():
		return
	if hero_player != null:
		hero_player.set("can_move", true)


func _process(delta: float) -> void:
	_time += delta

	var target_blend := 1.0 if desk_lamp_on else 0.0
	_lamp_blend = move_toward(_lamp_blend, target_blend, delta * 5.5)

	var micro_flicker: float = 0.0
	var cycle: float = fmod(_time, 7.8)
	if cycle > 7.25 and cycle < 7.42:
		micro_flicker = -0.09 * sin((cycle - 7.25) / 0.17 * PI)

	var lamp_wave: float = sin(_time * 1.85) * 0.022 + sin(_time * 6.9) * 0.009 + micro_flicker
	if desk_lamp_light:
		var base_desk_e := 0.59 if morning_window_light else 0.52
		desk_lamp_light.energy = maxf(0.0, (base_desk_e + lamp_wave) * _lamp_blend)
		desk_lamp_light.visible = _lamp_blend > 0.01
	if desk_lamp_halo:
		var base_halo_e := 0.18
		desk_lamp_halo.energy = maxf(0.0, (base_halo_e + lamp_wave * 0.55) * _lamp_blend)
		desk_lamp_halo.visible = _lamp_blend > 0.01

	if lamp_bounce:
		lamp_bounce.energy = (0.48 + lamp_wave) * _lamp_blend
	if lamp_cone:
		lamp_cone.visible = _lamp_blend > 0.01
		(lamp_cone.material as ShaderMaterial).set_shader_parameter("ray_color", Color(0.95, 0.72, 0.38, 0.11 * _lamp_blend))

	if piano_light:
		piano_light.energy = 0.26 + sin(_time * 1.4 + 0.9) * 0.015

	var cloud_drift := sin(_time * 0.32) * 0.055 + sin(_time * 0.79 + 1.3) * 0.025
	if projection:
		(projection.material as ShaderMaterial).set_shader_parameter("daylight", 1.0 + cloud_drift)
	if window_bounce:
		window_bounce.energy = (0.36 if morning_window_light else 0.19) + cloud_drift * 0.55
	if window_light:
		window_light.energy = 0.46 + sin(_time * 0.9) * 0.025
	if morning_window_light:
		morning_window_light.energy = 0.49 + cloud_drift * 0.65
	if window_god_rays != null and window_god_rays.material is ShaderMaterial:
		var ray_col := _base_ray_color
		ray_col.a = clampf(_base_ray_color.a * (1.0 + cloud_drift * 1.4), 0.04, 0.22)
		(window_god_rays.material as ShaderMaterial).set_shader_parameter("ray_color", ray_col)

	if hallway_warm_light:
		hallway_warm_light.energy = 0.96 + sin(_time * 1.15 + 0.7) * 0.022 + sin(_time * 3.7) * 0.007
	if kitchen_light:
		kitchen_light.energy = 0.90 + sin(_time * 1.05 + 2.1) * 0.020
	if entry_light:
		entry_light.energy = 0.78 + cloud_drift * 0.55

	if laptop_glow:
		laptop_glow.energy = 0.36 + sin(_time * 3.1) * 0.02 + sin(_time * 11.0) * 0.01
	if simple_laptop_glow:
		simple_laptop_glow.energy = 0.34 + sin(_time * 2.5) * 0.018 + sin(_time * 9.3) * 0.009
