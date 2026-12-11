extends SceneTree
## Capture driver for the title screen's two new doors.
##
##   godot --path godot --script res://tests/capture_menu.gd --quit-after 600
##
## A10 asks for "start, play, pause and quit by keyboard alone, with focus
## set on start". The author asked for the start half to become two:
## continue and new game. NEW GAME is the only destructive button in this
## project, so the frame that matters is the one where it has asked and
## not yet done anything.
##
## [b]It writes its save to a path of its own[/b], never
## `the_lost_save.json`. §3 rule 5, and more sharply than usual: the
## button being photographed erases a roster.
##
## [b]It must run windowed.[/b] A dummy renderer draws nothing.

const MENU := "res://game/menu.tscn"
const SAVE := "user://capture_menu_save.json"
const OUT_DIR := "res://../out"


func _init() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("capture_menu.gd needs a window; a dummy renderer "
			+ "would save black rectangles and call them a figure")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path(OUT_DIR))

	# A save worth continuing: a best clear and somebody in the hall.
	if FileAccess.file_exists(SAVE):
		DirAccess.remove_absolute(SAVE)
	var file := SaveFile.new(SAVE)
	file.save_best(14.93)
	file.save_rescued([0] as Array[int])
	await _shot("menu-continue.png", false)
	await _shot("menu-new-game.png", true)

	DirAccess.remove_absolute(SAVE)
	quit(0)


func _shot(name: String, armed: bool) -> void:
	var menu: Node = load(MENU).instantiate()
	menu.save_path = SAVE
	root.add_child(menu)
	for _i in 20:
		await process_frame
	if armed:
		(menu.get_node(^"Rows/NewGame") as Button).grab_focus()
		menu.new_game()
		for _i in 6:
			await process_frame

	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	image.save_png(OUT_DIR + "/" + name)
	print("wrote %-22s %d x %d   armed=%s   focus=%s"
		% [name, image.get_width(), image.get_height(), str(armed),
		str(root.get_viewport().gui_get_focus_owner())])
	menu.queue_free()
	await process_frame
