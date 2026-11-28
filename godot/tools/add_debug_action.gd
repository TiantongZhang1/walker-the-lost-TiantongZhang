extends SceneTree
## One-off: add Assignment 9's `toggle_ai_debug` action through Godot itself,
## so InputEventKey is serialized exactly as the engine expects rather than
## hand-written into the .ini. Kept as the provenance of that setting.
##
##   godot --headless --path godot --script res://tools/add_debug_action.gd
##
## [b]Why not extend `setup_input_map.gd`.[/b] That tool sets three actions
## and the main scene, and it does not know about `attack`, which Assignment
## 7 added. Re-running it would re-serialize settings this change has no
## business touching. This one adds exactly one key to exactly one action
## and refuses if that action already exists, so running it twice is safe
## and running it cannot quietly rewrite anything else.
##
## CHANGE-BRIEF.md §4.2 names the crossing: the map goes from four actions to
## five and `test_input_map.gd`'s count assertion changes from 4 to 5. That
## was predicted before this ran.

const ACTION := "toggle_ai_debug"


func _init() -> void:
	var path := "input/" + ACTION
	if ProjectSettings.has_setting(path):
		print("'%s' already exists; nothing to do." % ACTION)
		quit(0)
		return
	var event := InputEventKey.new()
	event.physical_keycode = KEY_F10
	var events: Array[InputEvent] = [event]
	ProjectSettings.set_setting(path, {"deadzone": 0.2, "events": events})
	var err := ProjectSettings.save()
	print("added '%s' on physical F10 -> ProjectSettings.save() = %d (0 == OK)"
		% [ACTION, err])
	quit(0 if err == OK else 1)
