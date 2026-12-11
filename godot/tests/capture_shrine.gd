extends SceneTree
## Capture driver for the one figure the design document asks for by name.
##
##   godot --path godot --script res://tests/capture_shrine.gd --quit-after 400
##
## §8, under "The Shrine, and why it is a graphics decision as much as a
## design one":
##
## > "The Shrine at the start (left) and after all four predecessors are
## > rescued (right). **Same room, same camera.** The faint figures on the
## > left are the four reserved places."
##
## So the figure is two photographs of one room, and the only honest way to
## take them is to let the game draw it twice -- once with an empty roster
## and once with a rescue in it -- without touching the camera between.
## This project has one rescuable predecessor, so the right-hand frame has
## one person in it and three ghosts, which is what the game can actually
## show.
##
## [b]It writes its roster to a path of its own[/b], never
## `the_lost_save.json`. `CHANGE-BRIEF.md` §3 rule 5, same as every suite.
##
## [b]It must run windowed.[/b] A dummy renderer draws nothing, so a
## headless capture saves two identical black rectangles -- which would
## look like evidence.

const SHRINE := "res://features/shrine/shrine.tscn"
const ROSTER := "user://capture_shrine_roster.json"
const OUT_DIR := "res://../out"


func _init() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("capture_shrine.gd needs a window; a dummy renderer "
			+ "would save two black frames and call them a figure")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path(OUT_DIR))

	# **The empty hall is photographed at a path that is DELETED, not at
	# no path at all.** An empty `save_path` is the one case `shrine_boot.gd`
	# steps in and supplies the player's real save -- so the "before"
	# frame would show however many people the author has actually
	# rescued, which on a finished playthrough is not an empty hall.
	if FileAccess.file_exists(ROSTER):
		DirAccess.remove_absolute(ROSTER)
	await _shot("shrine-before.png", ROSTER)

	var nobody: Array[int] = [0]
	SaveFile.new(ROSTER).save_rescued(nobody)
	await _shot("shrine-after.png", ROSTER)

	DirAccess.remove_absolute(ROSTER)
	quit(0)


func _shot(name: String, roster_path: String) -> void:
	var hall: Shrine = load(SHRINE).instantiate()
	hall.save_path = roster_path
	root.add_child(hall)
	# Let the hall settle: the player falls to the floor and the sprites
	# are dressed on the first frame, but one frame is not a drawn frame.
	for _i in 30:
		await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var path := OUT_DIR + "/" + name
	image.save_png(path)
	print("wrote %-20s %d x %d   %d of %d home"
		% [name, image.get_width(), image.get_height(),
		hall.people_home(), hall.place_count()])
	hall.queue_free()
	await process_frame
