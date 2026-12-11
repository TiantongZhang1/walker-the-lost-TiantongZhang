extends CanvasLayer

## Pause, and the end of a run. The only node in this game that stops the
## tree or changes the scene.
##
## [b]Why this is not in the HUD.[/b] `hud.gd` claims in its header that
## deleting it changes nothing, and `test_run_loop.gd` section E proves it
## by deleting it. A node that pauses the tree cannot make that claim. So
## the readout and the controls are two nodes: one is a window, the other
## is a door.
##
## [b]`process_mode` is ALWAYS, and that is the whole trick.[/b] Everything
## else in this project inherits, so `get_tree().paused = true` stops the
## player, the guard, the traps, the particles and `Run`'s clock — and
## leaves this node running to listen for the key that unpauses it.
## `CHANGE-BRIEF.md` §6 predicted the opposite as a failure case ("the
## guard keeps deciding while the game is paused"), because `process_mode`
## had never been set on anything in this project. `test_menu.gd` section B
## is the check.
##
## [b]Keyboard only, and focus is set in code.[/b] Every control here is a
## `Button` with an `accessibility_name`; navigation is `ui_up`/`ui_down`,
## activation is `ui_accept`, and pause is `ui_cancel` — all engine
## built-ins, so the project's own input map is unchanged and
## `test_input_map.gd`'s set comparison still holds.

const MENU_SCENE := "res://game/menu.tscn"
const SHRINE_SCENE := "res://features/shrine/shrine.tscn"

@onready var _panel: PanelContainer = $Panel
@onready var _title: Label = $Panel/Rows/Title
@onready var _detail: Label = $Panel/Rows/Detail
@onready var _primary: Button = $Panel/Rows/Primary
@onready var _secondary: Button = $Panel/Rows/Secondary

## **Off by default, and that is not a convenience.**
##
## This node pauses the whole tree when a run ends, which is right for a
## game and wrong for a harness: `test_guard_bt.gd` section E kills the
## guard and then keeps stepping frames, and `test_player_states.gd` kills
## the player. The first version of this file defaulted to true and froze
## 15 assertions across three suites that had done nothing wrong — their
## only assumption was that killing an actor does not stop the world's
## clock, which was true until the game grew an end state.
##
## So the room ships inert and the real run switches it on, in `main.gd`,
## in the same branch and for the same reason as `Progress.save_path`.
## The symmetry is the argument: a node in the shipped scene does not get
## to change the tree's mode until something outside it says so.
var pauses_on_end := false

var _run: Run = null
var _progress: Progress = null
## PLAYING with the panel up means paused; a finished run means ended.
var _paused := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_panel.visible = false
	_find()
	_primary.pressed.connect(_on_primary)
	_secondary.pressed.connect(_on_secondary)
	if _run != null:
		_run.state_changed.connect(_on_state_changed)


func _find() -> void:
	var root: Node = self
	while root.get_parent() != null and root.get_parent() != get_tree().root:
		root = root.get_parent()
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		if node is Run and _run == null:
			_run = node
		elif node is Progress and _progress == null:
			_progress = node
		for child in node.get_children():
			stack.append(child)


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):
		return
	if _run == null or _run.state != Run.State.PLAYING:
		return                                  # the end card owns the panel
	get_viewport().set_input_as_handled()
	if _paused:
		resume()
	else:
		pause()


## Public so a test can open the panel without synthesising a key, and so a
## later "pause" button could call the same door.
func pause() -> void:
	if _paused:
		return
	_paused = true
	get_tree().paused = true
	_show("PAUSED", _best_line(), "RESUME", "QUIT TO MENU")


func resume() -> void:
	if not _paused:
		return
	_paused = false
	get_tree().paused = false
	_panel.visible = false


func _best_line() -> String:
	if _progress == null or _progress.best_s < 0.0:
		return "no best yet"
	return "best  %5.2f" % _progress.best_s


func _on_state_changed(to: Run.State) -> void:
	match to:
		Run.State.PLAYING:
			_panel.visible = false
			get_tree().paused = false
		Run.State.CLEARED:
			_end("FLOOR CLEARED")
		Run.State.LOST:
			_end("THE LOST")


## **The two endings no longer offer the same two doors**, and A10 run 12
## is where that changed. The document's flow chart gives each of them its
## own arrow:
##
## > player dies -> soul returns to the Shrine, all gold lost, floor resets
## > boss purified -> ... -> player returns to the Shrine; the hall has one
## > more person
##
## A cleared floor offering "TRY AGAIN" was the card arguing with the
## game: you cleared it, and the thing waiting for you is a room with one
## more person in it. So CLEARED leads with the hall and keeps the title
## screen as the way out; LOST keeps the retry, because reloading the floor
## you just died on is a real thing a player wants and the flow chart's
## "floor resets" is what it is, and offers the hall underneath it.
func _doors_for(state: Run.State) -> Array:
	if state == Run.State.CLEARED:
		return ["TO THE SHRINE", "QUIT TO MENU"]
	return ["TRY AGAIN", "TO THE SHRINE"]


func _end(title: String) -> void:
	# The run has stopped counting but the world has not stopped moving:
	# without this the guard keeps swinging at a corpse behind the card.
	if pauses_on_end:
		get_tree().paused = true
	var doors := _doors_for(_run.state)
	_show(title, "%5.2f     %s" % [_run.elapsed_s, _best_line()],
		doors[0], doors[1])


func _show(title: String, detail: String, primary: String,
		secondary: String) -> void:
	_title.text = title
	_detail.text = detail
	_primary.text = primary
	_secondary.text = secondary
	_primary.accessibility_name = primary
	_secondary.accessibility_name = secondary
	_panel.visible = true
	# **In code, deferred.** A control cannot take focus on the frame its
	# ancestor becomes visible; the course's own note says
	# `grab_focus.call_deferred()` and this is the same reason.
	_primary.grab_focus.call_deferred()


func _on_primary() -> void:
	if _run != null and _run.state == Run.State.PLAYING:
		resume()
	elif _run != null and _run.state == Run.State.CLEARED:
		to_shrine()
	else:
		retry()


func _on_secondary() -> void:
	# Paused, or lost: the second door is the hall. Cleared: the title.
	if _run != null and _run.state == Run.State.LOST:
		to_shrine()
	else:
		to_menu()


func retry() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func to_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(MENU_SCENE)


func to_shrine() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(SHRINE_SCENE)
