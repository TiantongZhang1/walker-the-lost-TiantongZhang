extends SceneTree
## Capture driver for the approach-and-arena floors (§9.0.18, §9.0.19).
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
const OUT_DIR := "res://../out"
## West of the arch, where the minions and the chest are; and inside the
## arena, framed on the boss's patrol rather than on the arch, because a
## shot centred on the doorway is a picture of the doorway.
##
## The arena vantage is **70 px west of the boss, not on it**: the camera
## is aimed by standing the player somewhere, and standing them on the
## boss puts the player sprite on top of the thing the frame is about.
## 70 px puts the arch in the same frame as the thing behind it.
##
## **Every armed floor is photographed from the same two kinds of place**,
## not from the same two numbers: its arch is at 1220 and its boss patrols
## 1360..1540, so the vantages move with the floor. What the pair of
## pairs is for is the comparison -- §9.0.19 claims a style changes the
## MATERIAL and never the geometry, and four frames are how a person
## checks that an arena of cables and soot is the same ROOM as an arena
## of weeds and vines -- and floor three's bone chancel is the third
## answer to that same question.
const SHOTS: Array[Dictionary] = [
	{"name": "boss-room-approach.png",
		"spec": "res://features/floor/floor_01.tres", "x": 700.0},
	{"name": "boss-room-arena.png",
		"spec": "res://features/floor/floor_01.tres", "x": 1330.0},
	{"name": "boss-room-approach-02.png",
		"spec": "res://features/floor/floor_02.tres", "x": 780.0},
	{"name": "boss-room-arena-02.png",
		"spec": "res://features/floor/floor_02.tres", "x": 1380.0},
	{"name": "boss-room-approach-03.png",
		"spec": "res://features/floor/floor_03.tres", "x": 700.0},
	{"name": "boss-room-arena-03.png",
		"spec": "res://features/floor/floor_03.tres", "x": 1380.0},
	{"name": "boss-room-approach-04.png",
		"spec": "res://features/floor/floor_04.tres", "x": 700.0},
	{"name": "boss-room-arena-04.png",
		"spec": "res://features/floor/floor_04.tres", "x": 1380.0},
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

	var spec: FloorSpec = load(str(shot["spec"]))
	var build: FloorBuild = room.get_node(^"FloorBuild")
	build.apply(spec)

	# The camera follows the player, so the player is how the camera is
	# aimed. **Held for 120 frames, not 24.** `capture_floors.gd` holds 24
	# and is right to: its four vantages are all within a screen of the
	# spawn. The arena is 1324 px from it, and at 24 frames the smoothed
	# follow had travelled 924 of them -- the first arena frame was a
	# picture of the approach with the arch at the edge of it.
	# **The camera is aimed by a fixture that cannot win the fight it is
	# standing in.** Floor one's two vantages happen to sit between its
	# three traps and 120 px from its boss, so the first version of this
	# script got away with pinning a live player in a live room. Floor
	# two has five traps, four crawlers and a boss with a ranged attack,
	# and the first floor-two frame came out as the LOST card over a dead
	# player: a picture of the overlay, not of the arena.
	#
	# So every enemy gets `strike_enabled = false` -- the cost script's
	# own switch, "decide, but do not touch anything outside yourself",
	# so the crawlers still stand where they patrol and the boss still
	# turns to face you -- and the fixture's health is put back every
	# frame, which covers the traps as well. **Nothing is removed from
	# the room**, because what the frame is for is seeing what is in it.
	#
	# **And it is blind, which is what keeps it out of the player's
	# lap.** The fixture is also the camera, so a boss that walks over to
	# the thing aiming the shot ends up standing ON it -- both arena
	# frames came out that way. `sight_px = 0` makes every `PlayerInSight`
	# answer no, so each one patrols the posts its floor gave it and the
	# boss stays where the arena says it lives. The boss's two posts are
	# collapsed onto its spawn so it holds still rather than pacing out
	# of frame during the 120 frames the camera takes to arrive.
	for node in room.get_children():
		if node is Guard:
			var g := node as Guard
			g.strike_enabled = false
			g.sight_px = 0.0
			g.post_west = g.global_position.x
			g.post_east = g.global_position.x
	var pen_now := room.get_node_or_null(^"Minions")
	if pen_now != null:
		for one in pen_now.get_children():
			if one is Guard:
				(one as Guard).strike_enabled = false
				(one as Guard).sight_px = 0.0

	var player: Node2D = room.get_node(^"Player")
	for _i in 120:
		player.global_position = Vector2(float(shot["x"]), 150.0)
		player.set("health", Player.MAX_HEALTH)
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
	print("wrote %-28s %d x %d  camera x=%4d  minions=%d  bosses=%d  arch x=%d  style=%d"
		% [file_name, image.get_width(), image.get_height(), int(shot["x"]),
		minions, bosses, int(spec.boss_room_from), spec.arena_style])
	room.queue_free()
	await process_frame
