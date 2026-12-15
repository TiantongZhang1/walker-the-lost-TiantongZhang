extends SceneTree
## Capture driver for floor one's approach and its arena (§9.0.18).
##
##   godot --path godot --script res://tests/capture_boss_room.gd --quit-after 900
##
## `test_boss_room.gd` asserts that the arch stands on the floor, that the
## weeds grow east of it and nowhere else, and that exactly one Guard in
## the room is the boss. **None of that is a picture.** Whether a giant
## slime reads as a boss rather than as a bigger small thing, and whether
## the arena reads as a different room rather than as the same room with
## some grass in it, is a verdict the author gives in `TUNING.md` after
## looking at these two frames.
##
## Same floor, same camera height, two vantages -- so what differs between
## the frames is only where in the floor you are standing.
##
## [b]It must run windowed.[/b] A dummy renderer draws nothing.

const MAIN := "res://game/main.tscn"
const SPEC := "res://features/floor/floor_01.tres"
const OUT_DIR := "res://../out"
## West of the arch, where the minions and the chest are; and inside the
## arena, framed on the boss's patrol rather than on the arch, because a
## shot centred on the doorway is a picture of the doorway.
##
## The arena vantage is **1520, not the boss's own 1400**: the camera is
## aimed by standing the player somewhere, and standing them on the boss
## puts the player sprite on top of the thing the frame is about.
const SHOTS: Array[Dictionary] = [
	{"name": "boss-room-approach.png", "x": 700.0},
	{"name": "boss-room-arena.png", "x": 1520.0},
]


func _init() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("capture_boss_room.gd needs a window; a dummy renderer "
			+ "would save two black rectangles and call them a study")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path(OUT_DIR))
	for shot in SHOTS:
		await _shot(shot)
	quit(0)


func _shot(shot: Dictionary) -> void:
	var room: Node = load(MAIN).instantiate()
	root.add_child(room)
	for _i in 10:
		await process_frame

	var spec: FloorSpec = load(SPEC)
	var build: FloorBuild = room.get_node(^"FloorBuild")
	build.apply(spec)

	# The camera follows the player, so the player is how the camera is
	# aimed. **Held for 120 frames, not 24.** `capture_floors.gd` holds 24
	# and is right to: its four vantages are all within a screen of the
	# spawn. The arena is 1324 px from it, and at 24 frames the smoothed
	# follow had travelled 924 of them -- the first arena frame was a
	# picture of the approach with the arch at the edge of it.
	var player: Node2D = room.get_node(^"Player")
	for _i in 120:
		player.global_position = Vector2(float(shot["x"]), 150.0)
		await process_frame

	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var file_name: String = shot["name"]
	image.save_png(OUT_DIR + "/" + file_name)

	var minions := 0
	var bosses := 0
	for node in room.get_children():
		if node is Guard:
			if (node as Guard).is_boss:
				bosses += 1
	var pen := room.get_node_or_null(^"Minions")
	if pen != null:
		minions = pen.get_child_count()
	print("wrote %-26s %d x %d   camera x=%4d  minions=%d  bosses=%d  arch at x=%d"
		% [file_name, image.get_width(), image.get_height(), int(shot["x"]),
		minions, bosses, int(spec.boss_room_from)])
	room.queue_free()
	await process_frame
