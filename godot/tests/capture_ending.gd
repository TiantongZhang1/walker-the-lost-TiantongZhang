extends SceneTree
## Capture driver for the ending: the full hall, her last words, and the
## light taking everybody but her.
##
##   godot --path godot --script res://tests/capture_ending.gd --quit-after 900
##
## [b]It must run windowed.[/b] A dummy renderer draws nothing, so a
## headless run of this saves five black rectangles -- which would look
## like evidence. `capture_shrine.gd` says the same thing and means it the
## same way.
##
## [b]Both doors are pointed nowhere.[/b] The ending finishes by calling
## `Shrine.to_menu()`, and a capture rig that changed to the title screen
## would photograph the title screen. `Shrine._leave_to` records the
## attempt and refuses a path that is not a scene, so the hall stays up
## and the last frame is the last frame of the game.
##
## [b]It writes its roster to a path of its own[/b], never
## `the_lost_save.json` -- §3 rule 5, same as every suite in here.

const SHRINE := "res://features/shrine/shrine.tscn"
const ROSTER := "user://capture_ending_roster.json"
const OUT_DIR := "res://../out"
const GODDESS_X := 300.0
const STAND_Y := 246.0


func _init() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("capture_ending.gd needs a window")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path(OUT_DIR))
	var all_four: Array[int] = [0, 1, 2, 3]
	SaveFile.new(ROSTER).save_rescued(all_four)

	var hall: Shrine = load(SHRINE).instantiate()
	hall.save_path = ROSTER
	hall.menu_scene = ""
	hall.floor_scene = ""
	root.add_child(hall)
	var player: Player = hall.get_node(^"Player")
	for _i in 30:
		player.global_position = Vector2(GODDESS_X, STAND_Y)
		await process_frame
	print("%d of %d home" % [hall.people_home(), hall.place_count()])
	await _shot("ending-hall.png")

	# Her last conversation, on its last line.
	var voice: Talker = null
	for t in hall.talkers():
		if t.speaker_id == "goddess":
			voice = t
	hall.talk_to(voice)
	var box := hall.dialogue()
	while box.line_index() < box.line_count() - 1:
		box.advance()
	for _i in 4:
		await process_frame
	await _shot("ending-goddess.png")

	# The last line read out starts it.
	box.advance()
	for _i in 2:
		await process_frame
	await _frames(int(Ascension.RISE_SECONDS * 60.0 * 0.45))
	await _shot("ending-rising.png")
	await _frames(int(Ascension.RISE_SECONDS * 60.0 * 0.45))
	await _shot("ending-fading.png")
	await _frames(int((Ascension.TOTAL_SECONDS - Ascension.RISE_SECONDS)
		* 60.0) + 20)
	await _shot("ending-card.png")
	print("phase %d, left to '%s'" % [hall.ascension().phase, hall.left_to])

	DirAccess.remove_absolute(ROSTER)
	quit(0)


func _frames(n: int) -> void:
	var target := Engine.get_physics_frames() + n
	while Engine.get_physics_frames() < target:
		await process_frame


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	image.save_png(OUT_DIR + "/" + name)
	print("wrote %-22s %d x %d" % [name, image.get_width(), image.get_height()])
