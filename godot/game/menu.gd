extends Control

## The front door. Until this scene existed the game had none: launching it
## dropped you into the room mid-air with no title, no way out and nothing
## saying what had been achieved before.
##
## [b]Keyboard alone, and focus is set in code.[/b] `START` takes focus one
## frame after the scene starts — deferred, because a control cannot take
## focus on the frame its tree is still being built. `ui_up`/`ui_down`
## move between the two buttons, `ui_accept` presses the focused one, and
## every button carries an `accessibility_name`: `draw_string` text has no
## accessible name, a `Button` does.
##
## [b]It reads the save, and it is the only reason the save is visible.[/b]
## `Progress` lives in the room, not here, so this scene builds its own
## `SaveFile` at the same path `main.gd` uses and reads the best. Reading
## is safe from anywhere; writing is not, which is why only `main.gd`
## hands out a path to write to.

## **START opens the HALL, not the floor.** The design document's flow
## chart has exactly one arrow out of the title screen and it goes to the
## hub: `Title screen | HUB -- the Shrine | [descend] | FLOOR n`. Going
## straight to the floor skipped the room the game is about.
const ROOM_SCENE := "res://features/shrine/shrine.tscn"
const SAVE_PATH := "user://the_lost_save.json"

@onready var _start: Button = $Rows/Start
@onready var _quit: Button = $Rows/Quit
@onready var _best: Label = $Rows/Best


func _ready() -> void:
	_start.accessibility_name = "Enter the Shrine"
	_quit.accessibility_name = "Quit the game"
	_start.pressed.connect(start)
	_quit.pressed.connect(quit)
	_best.text = _best_line()
	_start.grab_focus.call_deferred()


## Read-only, and tolerant: a save that is missing, corrupt or from a newer
## build all come back the same way here — no best to show. The menu is not
## the place to explain a save error, but it does not pretend the file was
## fine either; `Progress.last_message` carries the detail in-game.
func _best_line() -> String:
	var result := SaveFile.new(SAVE_PATH).load_best()
	if result.status == SaveFile.Status.OK and result.best_s >= 0.0:
		return "best clear   %5.2f s" % result.best_s
	if result.status == SaveFile.Status.NEWER:
		return "save is from a newer build"
	if result.status == SaveFile.Status.CORRUPT:
		return "save unreadable"
	return "no clear yet"


func start() -> void:
	get_tree().change_scene_to_file(ROOM_SCENE)


func quit() -> void:
	get_tree().quit()
