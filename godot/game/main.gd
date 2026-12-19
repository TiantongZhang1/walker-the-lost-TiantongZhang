extends Node2D
## Diagnostics only. Prints what the engine ACTUALLY initialised, so that
## "Forward+ works on this machine" is a recorded line of output rather than
## somebody's impression of the window.
##
## CHANGE-BRIEF.md section 0 owes this check: Forward+ was set on 2026-10-23
## and every run since has been headless, which uses a dummy renderer and
## proves nothing.

func _ready() -> void:
	# Headless loads this scene once per test scenario, and its answer is
	# worthless there anyway: the dummy renderer names a driver it never
	# initialised. Only a real run has anything to say.
	if DisplayServer.get_name() == "headless":
		return

	# **The only place in this project that names a save path.**
	# `Progress.save_path` is empty by default and empty means never write
	# (`features/save/progress.gd` says why, and `CHANGE-BRIEF.md` §6
	# predicted the failure it prevents). A real windowed run is the one
	# session that should persist, and this early return has distinguished
	# one from the other since Assignment 5 -- it was written for the
	# renderer check and it is exactly the line this needs.
	var progress := get_node_or_null(^"Progress") as Progress
	if progress != null:
		progress.save_path = "user://the_lost_save.json"
		print("[save] ", progress.last_message)

	# Same shape, same reason: the room ships inert and a real run switches
	# it on. See `features/ui/overlay.gd`'s comment on `pauses_on_end`.
	var overlay := get_node_or_null(^"Overlay")
	if overlay != null:
		overlay.set("pauses_on_end", true)

	# Third of the same shape, A10: the hit stop pauses the tree for four
	# physics frames on a landed blow, which is 67 ms of weight in a real
	# run and a stalled suite in a headless one. `effects/combat_feedback.gd`
	# ships it at 0 and says why.
	var feedback := get_node_or_null(^"CombatFeedback")
	if feedback != null:
		feedback.set("hit_stop_frames", 4)

	# Fifth of the same shape, A10 run 14: the room is one scene and four
	# `FloorSpec` resources, and which one it is comes from the roster the
	# save already holds -- §3's descent gate means the four predecessors
	# are met in floor order, so the number already home IS the floor.
	# Empty means "do not ask, I am floor one", which is what every
	# headless suite wants and gets.
	var build := get_node_or_null(^"FloorBuild") as FloorBuild
	if build != null:
		build.save_path = "user://the_lost_save.json"
		build.apply(build._choose())
		print("[floor] ", build.last_message, "  ", build.spec.title,
			" -- ", build.spec.theme)
	# Sixth of the same shape, A10 run 14c: the weapon is chosen in the
	# hall and carried onto the floor, so the floor reads the same file the
	# hall wrote. A headless suite gets no path, so it gets `player.gd`'s
	# own default -- the sword -- which is what every suite written before
	# weapons existed was written against.
	var player := get_node_or_null(^"Player") as Player
	if player != null:
		var saved := SaveFile.new("user://the_lost_save.json").load_best()
		# A10 run 20, corrected in run 21: BOTH come from the file -- the
		# LINE the player chose and the TIER the merchant has handed over.
		# The roster earns a tier; it does not deliver one, so a player who
		# has not been to see him walks down with the blade they came up
		# with. One function, two equip sites -- the other is the hall's.
		var blade := WeaponRack.held(saved.weapon_id, saved.weapon_tier)
		if blade != null:
			player.equip(blade)
			print("[weapon] ", blade.display_name)

	var method: String = ProjectSettings.get_setting(
		"rendering/renderer/rendering_method", "<unset>")
	print("--- renderer check ---")
	print("  project.godot asks for : ", method)
	print("  actually running       : ", RenderingServer.get_current_rendering_method())
	print("  driver                 : ", RenderingServer.get_current_rendering_driver_name())
	print("  adapter                : ", RenderingServer.get_video_adapter_name())
	print("  adapter vendor         : ", RenderingServer.get_video_adapter_vendor())
	print("  window size            : ", DisplayServer.window_get_size())
	print("----------------------")
