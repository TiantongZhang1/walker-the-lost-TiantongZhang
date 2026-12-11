extends SceneTree
## Capture driver for §7.3's half of the hall: the people in it talking.
##
##   godot --path godot --script res://tests/capture_dialogue.gd --quit-after 600
##
## §7.3 is [decided] -- the hub NPCs are "a small service plus dialogue,
## **with the weight on the dialogue**" -- and §4 lists the dialogue box
## itself as [proposal]. A sentence in a brief does not show whether a box
## with a line in it reads at 640 x 360 with a 10 px font, so the game
## draws three of them and the author looks.
##
## One frame per speaker: the goddess with somebody already home (she says
## his name), the blacksmith with his forge cold, and the first
## predecessor standing where his own outline used to be.
##
## [b]It writes its roster to a path of its own[/b], never
## `the_lost_save.json` -- `CHANGE-BRIEF.md` §3 rule 5. And it is a
## deliberately DELETED path rather than an empty one, which is the trap
## `capture_shrine.gd` fell into: an empty `save_path` is exactly the case
## `shrine_boot.gd` takes over and fills with the player's real save.
##
## [b]It must run windowed.[/b] A dummy renderer draws nothing.

const SHRINE := "res://features/shrine/shrine.tscn"
const ROSTER := "user://capture_dialogue_roster.json"
const OUT_DIR := "res://../out"
const STAND_Y := 246.0


func _init() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("capture_dialogue.gd needs a window; a dummy renderer "
			+ "would save black rectangles and call them a figure")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path(OUT_DIR))

	# The first visit: nobody is home, and these three are the only place
	# the game explains itself. Both frames come from the longest line of
	# each introduction, because a box that clips is a box that clips on
	# the longest line and nowhere else.
	if FileAccess.file_exists(ROSTER):
		DirAccess.remove_absolute(ROSTER)
	await _shot("dialogue-intro-goddess.png", ROSTER, "goddess", 1)
	await _shot("dialogue-intro-blacksmith.png", ROSTER, "blacksmith", 1)

	# And the second visit, after floor one.
	var first: Array[int] = [0]
	SaveFile.new(ROSTER).save_rescued(first)
	await _shot("dialogue-after-oren.png", ROSTER, "goddess", 0)
	await _shot("dialogue-oren.png", ROSTER, "pred0", 1)

	DirAccess.remove_absolute(ROSTER)
	quit(0)


## `line` picks which line of the script is on screen, because the
## interesting sentence is not always the first one.
func _shot(name: String, roster_path: String, speaker_id: String,
		line: int) -> void:
	var hall: Shrine = load(SHRINE).instantiate()
	hall.save_path = roster_path
	root.add_child(hall)
	for _i in 20:
		await process_frame

	# Stand the player next to them, the way the player would. The prompt
	# is not in the frame -- the hall hides every prompt while the box is
	# open, which is the behaviour being photographed as much as the box.
	var who: Talker = null
	for talker in hall.talkers():
		if talker.speaker_id == speaker_id:
			who = talker
	# Beside them, not on top of them. The talk reach is 40 px wide, so
	# a player standing 18 px to the left is inside it and the speaker is
	# still visible, which is where a player actually ends up.
	var player: Player = hall.get_node(^"Player")
	for _i in 6:
		player.global_position = Vector2(who.global_position.x - 18.0, STAND_Y)
		await process_frame

	hall.talk_to(who)
	for _i in line:
		hall.dialogue().advance()
	for _i in 10:
		await process_frame

	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	image.save_png(OUT_DIR + "/" + name)
	print("wrote %-28s %d x %d   %s: %s"
		% [name, image.get_width(), image.get_height(),
		hall.dialogue().speaker(), hall.dialogue().current_line()])
	hall.queue_free()
	await process_frame
