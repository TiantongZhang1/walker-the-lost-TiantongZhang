extends SceneTree
## Capture driver for the blacksmith's two upgrades.
##
##   godot --path godot --script res://tests/capture_blades.gd --quit-after 900
##
## Three frames of the same swing with the three blades on the sword line,
## caught on the frame `Hitbox.monitoring` is true -- the live frame, which
## is the only one where the length of the thing is the point -- and a
## fourth of the cut the keen blade throws, in flight.
##
## [b]It must run windowed.[/b] A dummy renderer draws nothing, so headless
## this saves four black rectangles, which would look like evidence.
## `capture_shrine.gd` and `capture_ending.gd` say the same thing.

const PLAYER := "res://features/player/player.tscn"
const OUT_DIR := "res://../out"
const FLOOR_TOP_Y := 200.0


func _init() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("capture_blades.gd needs a window")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path(OUT_DIR))

	var names := ["blade-0-shipped.png", "blade-1-long.png",
		"blade-2-keen.png"]
	for tier in WeaponRack.SWORD_LINE.size():
		await _shot(tier, names[tier], 0.0)
	# The cut, well clear of the player.
	await _shot(2, "blade-2-cut.png", 60.0)
	quit(0)


func _shot(tier: int, name: String, wait_px: float) -> void:
	var w := Node2D.new()
	var ground := StaticBody2D.new()
	ground.collision_layer = 1
	ground.position = Vector2(320, FLOOR_TOP_Y + 80.0)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(640, 160)
	shape.shape = rect
	ground.add_child(shape)
	w.add_child(ground)
	var cam := Camera2D.new()
	cam.position = Vector2(320, 180)
	w.add_child(cam)

	var player: Player = load(PLAYER).instantiate()
	player.position = Vector2(240, FLOOR_TOP_Y - 18.0)
	w.add_child(player)
	root.add_child(w)
	await _frames(4)
	var blade := load(WeaponRack.SWORD_LINE[tier]) as Weapon
	player.equip(blade)
	await _frames(2)

	_key(KEY_J, true)
	await _frames(1)
	_key(KEY_J, false)
	var box: Area2D = player.get_node(^"Hitbox")
	var spent := 0
	while not box.monitoring and spent < 60:
		await _frames(1)
		spent += 1
	# **The cut frame waits on the CUT, not on a stopwatch.** The first
	# version waited 0.30 s after the hitbox opened and photographed an
	# empty room: a windowed run renders slower than it simulates, so a
	# loop that polls `monitoring` from `process_frame` can find the
	# window several physics frames late, and the wave is only alive for
	# 25 of them. Asking the wave how far it has gone cannot drift.
	if wait_px > 0.0:
		var spent_f := 0
		while spent_f < 60:
			var cut := _wave(w)
			if cut == null or cut.travelled >= wait_px:
				break
			await _frames(1)
			spent_f += 1

	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	image.save_png(OUT_DIR + "/" + name)
	# The cut is the only thing in these four frames that can be absent
	# without the picture looking wrong, so the line says where it is.
	var cut := _wave(w)
	var where := "none in the room"
	if cut != null:
		where = "cut at +%.0f px" % (cut.global_position.x - player.global_position.x)
	print("wrote %-22s %s  blade %.0f px, box to %.1f px, threw %d, %s"
		% [name, blade.display_name, blade.blade_px, blade.box_far(),
			player.bolts_fired, where])
	w.queue_free()
	await process_frame


## The first live `MagicBolt` in the room, or null once it is spent.
func _wave(w: Node) -> MagicBolt:
	for who in w.get_children():
		if who is MagicBolt:
			return who as MagicBolt
	return null


func _key(code: Key, pressed: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = code
	e.pressed = pressed
	Input.parse_input_event(e)
	Input.flush_buffered_events()


func _frames(n: int) -> void:
	var target := Engine.get_physics_frames() + n
	while Engine.get_physics_frames() < target:
		await process_frame
