extends SceneTree

# godot --headless --script res://tools/verify_room_play.gd

var fails := 0
var checks := 0
var scene
var player


func _initialize():
	go.call_deferred()


func check(ok, msg):
	checks += 1
	if not ok:
		fails += 1
		print("FAIL ", msg)


func check_path(a, b, block = ""):
	var motion = KinematicCollision2D.new()
	var hit = player.test_move(Transform2D(0, a), b - a, motion)
	var name_found = str(motion.get_collider().name) if hit else ""
	check(name_found == block, str(a, " -> ", b, " expected ", block, " got ", name_found))


func near(x, y, f, id):
	player.position = Vector2(x, y)
	player.facing_row = f
	check(scene._nearby() == id, str(x, ", ", y, " facing ", f, " expected ", id, " got ", scene._nearby()))


func key(k):
	var e = InputEventKey.new()
	e.pressed = true
	e.keycode = k
	scene._unhandled_input(e)


func go():
	for room in ['house', 'dorm']:
		scene = load("res://" + room + "_modular.tscn").instantiate()
		root.add_child(scene)
		current_scene = scene
		await physics_frame
		await physics_frame
		player = scene.get_node('YSort/Player')
		await create_timer(.76).timeout
		check(player.can_move, "intro blocks movement")
		check(scene._interaction_box.size == root.get_visible_rect().size and scene._interaction_box.size.x > 0, "dialogue covers the viewport")
		check(not player.test_move(player.transform, Vector2(1, 1)), "spawn")
		if room == 'house':
			check_path(player.position, Vector2(860, 384))
			check_path(Vector2(384, 384), Vector2(384, 124))
			check_path(Vector2(640, 384), Vector2(640, 124))
			check_path(Vector2(896, 384), Vector2(896, 112))
			check_path(Vector2(104, 331), Vector2(48, 331), "SingleBed")
			check_path(Vector2(104, 384), Vector2(48, 384), "SingleBed")
			check_path(Vector2(188, 390), Vector2(188, 328), "DeskChair")
			check_path(Vector2(212, 380), Vector2(212, 318), "SimpleDesk")
			check_path(Vector2(936, 370), Vector2(936, 449), "KitchenTable")
			check_path(Vector2(970, 373), Vector2(970, 321), "KitchenWallUnit")
			check_path(Vector2(116, 387), Vector2(116, 299), "HouseMap")
			check_path(Vector2(296, 148), Vector2(342, 148), "BrotherBed")
			check_path(Vector2(706, 195), Vector2(706, 141), "RedBed")
			near(98, 332, 3, 'window')
			near(91, 332, 1, 'bed')
			near(176, 403, 0, 'drafts')
			near(975, 353, 3, 'kitchen')
			near(936, 404, 0, 'table')
			near(188, 370, 3, 'desk')
		else:
			check_path(Vector2(180, 168), Vector2(180, 225))
			check_path(Vector2(180, 225), Vector2(615, 225))
			check_path(Vector2(156, 156), Vector2(156, 94), "UprightPiano")
			check_path(Vector2(256, 165), Vector2(256, 104), "DeskChair")
			check_path(Vector2(279, 165), Vector2(279, 104), "ComposerDesk")
			check_path(Vector2(122, 140), Vector2(57, 140), "SingleBed")
			near(98, 126, 3, 'window')
			near(95, 150, 1, 'bed')
			near(152, 121, 3, 'piano')
			near(248, 191, 3, 'drafts')
			near(255, 154, 3, 'desk')
		key(KEY_F)
		await create_timer(.3).timeout
		check(not scene.desk_lamp_on and scene.lamp_bounce.energy == 0 and not scene.desk_lamp_light.visible and not scene.desk_lamp_halo.visible, "F off")
		check(not scene.lamp_cone or not scene.lamp_cone.visible, "lamp cone off")
		key(KEY_E)
		check(scene._interaction_box.current_title == "РАБОЧИЙ СТОЛ" and not player.can_move and 'темноте' in scene._interaction_box.pages[0], "E while dark")
		key(KEY_F)
		check(not scene.desk_lamp_on, "F blocked in dialog")
		key(KEY_E)
		key(KEY_E)
		await create_timer(.4).timeout
		check(player.can_move and not scene._interaction_box.is_open(), "E returns control")
		key(KEY_F)
		await create_timer(.3).timeout
		check(scene.desk_lamp_on and scene.lamp_bounce.energy > 0.3 and scene.desk_lamp_light.visible, "F on")
		player.position = Vector2(62, 438) if room == 'house' else Vector2(63, 199)
		key(KEY_F)
		check(scene.desk_lamp_on, "F ignored away from desk")
		print(room, ' checked')
		scene.queue_free()
		await process_frame
	root.get_node("SoundManager").stop_music()
	await create_timer(.25).timeout
	print(checks, " checks ", fails, " failures")
	quit(fails)
