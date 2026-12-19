extends SceneTree
## Capture driver for run 21: the merchant, the way down, and the corner.
##
##   godot --path godot --script res://tests/capture_upgrade.gd --quit-after 1200
##
## Four frames for the three things the author asked for:
##
## | | |
## |---|---|
## | `upgrade-mark.png` | one home, nothing collected -- the mark over the merchant, and the way down at the far end of the room |
## | `upgrade-given.png` | one word with him: the mark is out and he is saying what he did |
## | `upgrade-stair.png` | standing on the stair, on the RIGHT, with its prompt up |
## | `upgrade-hud.png` | a real floor with the keen blade in hand and its icon in the corner |
##
## [b]It writes its roster to a path of its own[/b], never
## `the_lost_save.json` -- `CHANGE-BRIEF.md` §3 rule 5, the same precaution
## `capture_shrine.gd` takes and for the same reason: §9.0.10 recorded a
## capture that photographed the author's own save and called it a figure.
##
## [b]It must run windowed.[/b] A dummy renderer draws nothing, so headless
## this saves four black rectangles, which would look like evidence.

const SHRINE := "res://features/shrine/shrine.tscn"
const MAIN := "res://game/main.tscn"
const ROSTER := "user://capture_upgrade_roster.json"
const OUT_DIR := "res://../out"


func _init() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("capture_upgrade.gd needs a window")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path(OUT_DIR))

	if FileAccess.file_exists(ROSTER):
		DirAccess.remove_absolute(ROSTER)
	var one: Array[int] = [0]
	SaveFile.new(ROSTER).save_rescued(one)

	var hall: Shrine = load(SHRINE).instantiate()
	hall.save_path = ROSTER
	hall.floor_scene = ""
	hall.menu_scene = ""
	root.add_child(hall)
	var player: Player = hall.get_node(^"Player")
	var merchant: Node2D = null
	for who in hall.get_node(^"People").get_children():
		var voice: Talker = who.get_node_or_null(^"Talker")
		if voice != null and voice.speaker_id == Shrine.MERCHANT_ID:
			merchant = who as Node2D
	# **Inside his reach**, so the frame shows the mark and the talk prompt
	# at once -- which is the only way to see that the two do not collide.
	player.global_position = merchant.global_position + Vector2(18, 0)
	await _frames(40)
	await _shot("upgrade-mark.png",
		"offered %d, collected %d" % [hall.offered_tier(), hall.weapon_tier])

	for t in hall.talkers():
		if t.speaker_id == Shrine.MERCHANT_ID:
			hall.talk_to(t)
	await _frames(6)
	await _shot("upgrade-given.png",
		"collected %d, holding %s" % [hall.weapon_tier,
			player.weapon.resource_path.get_file()])
	hall.dialogue().close()

	var stair: Area2D = hall.get_node(^"Stair")
	# On the stair's column but on the FLOOR's row: dropped in from the
	# stair's own y the rig is still mid-fall and the figure photographs
	# tilted, which is a capture artefact that looks like a bug.
	player.global_position = Vector2(stair.global_position.x,
		player.global_position.y)
	await _frames(20)
	await _shot("upgrade-stair.png",
		"stair at x %.0f of 640" % stair.global_position.x)
	hall.queue_free()
	await _frames(2)
	DirAccess.remove_absolute(ROSTER)

	# The HUD, on a real floor, with the blade the merchant just handed over.
	var floor_scene: Node = load(MAIN).instantiate()
	root.add_child(floor_scene)
	await _frames(40)
	var runner: Player = _find_player(floor_scene)
	runner.equip(load("res://features/weapon/sword_keen.tres") as Weapon)
	await _frames(4)
	await _shot("upgrade-hud.png",
		"holding %s" % runner.weapon.display_name)
	quit(0)


func _find_player(node: Node) -> Player:
	if node is Player:
		return node as Player
	for child in node.get_children():
		var found := _find_player(child)
		if found != null:
			return found
	return null


func _shot(name: String, note: String) -> void:
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	image.save_png(OUT_DIR + "/" + name)
	print("wrote %-22s %s" % [name, note])


func _frames(n: int) -> void:
	var target := Engine.get_physics_frames() + n
	while Engine.get_physics_frames() < target:
		await process_frame
