extends Control

## The front door. Until this scene existed the game had none: launching it
## dropped you into the room mid-air with no title, no way out and nothing
## saying what had been achieved before.
##
## [b]Keyboard alone, and focus is set in code.[/b] One button takes focus
## a frame after the scene starts -- deferred, because a control cannot
## take focus on the frame its tree is still being built. `ui_up`/`ui_down`
## move around the three buttons, `ui_accept` presses the focused one, and
## every button carries an `accessibility_name`: `draw_string` text has no
## accessible name, a `Button` does.
##
## [b]It reads the save, and it is the only reason the save is visible.[/b]
## `Progress` lives in the room, not here, so this scene builds its own
## `SaveFile` at the same path `main.gd` uses. Reading is safe from
## anywhere; writing is not -- and this scene is the one exception, because
## NEW GAME is a write the player asked for in so many words.
##
## [b]Which button starts focused is the save's answer, not a constant.[/b]
## With something to continue, CONTINUE; with an untouched file, NEW GAME.
## A title screen whose default action is "throw away your progress" is a
## title screen waiting for somebody to hit Enter twice.

## **CONTINUE and NEW GAME both open the HALL, not the floor.** The design
## document's flow chart has exactly one arrow out of the title screen and
## it goes to the hub: `Title screen | HUB -- the Shrine | [descend] |
## FLOOR n`. Going straight to the floor skipped the room the game is about.
const ROOM_SCENE := "res://features/shrine/shrine.tscn"
const DEFAULT_SAVE_PATH := "user://the_lost_save.json"

## [b]The path is a variable for the reason `Progress.save_path` and
## `Shrine.save_path` are, and now it matters more than it did.[/b] Until
## NEW GAME existed this scene only ever READ the save, so a suite that
## opened the menu could not hurt anything. It writes now. §3 rule 5 --
## "tests never touch the player's real `user://`" -- stops being a
## formality the moment one button on this screen can erase a roster.
##
## It defaults to the real file rather than to empty, because unlike those
## two this scene has nobody above it to hand it a path: it is the front
## door. A test assigns before `add_child`.
var save_path := DEFAULT_SAVE_PATH

## NEW GAME is destructive and asks once, in place. Two constants rather
## than two labels, because the test reads them.
const NEW_GAME_TEXT := "NEW GAME"
const CONFIRM_TEXT := "ERASE THE HALL?"
const CONFIRM_NOTE := "the hall empties. your best clear is kept."

@onready var _continue: Button = $Rows/Continue
@onready var _new_game: Button = $Rows/NewGame
@onready var _quit: Button = $Rows/Quit
@onready var _best: Label = $Rows/Best
@onready var _note: Label = $Rows/Note

## True between the first press of NEW GAME and the second. Reset by
## pressing ESC, or simply by moving the focus off the button -- a player
## who arrows away has changed their mind.
var _confirming := false
## The save as it was when this scene opened. Read once: two reads can
## disagree, and the only thing that writes between them is this scene.
var _save: SaveFile.Result = null


func _ready() -> void:
	_save = SaveFile.new(save_path).load_best()
	_continue.accessibility_name = "Continue in the Shrine"
	_new_game.accessibility_name = "Start a new game, emptying the Shrine"
	_quit.accessibility_name = "Quit the game"
	_continue.pressed.connect(start)
	_new_game.pressed.connect(new_game)
	_quit.pressed.connect(quit)
	_new_game.focus_exited.connect(_disarm)
	_best.text = _best_line()
	_disarm()
	var first: Button = _continue if has_progress() else _new_game
	first.grab_focus.call_deferred()


## Is there anything to continue? A best time or somebody in the hall. A
## save that is missing, corrupt or newer is not something to continue,
## and the answer is the same in all three cases on purpose: this is a
## focus decision, not a diagnosis. `Progress.last_message` carries the
## detail in-game and `_best_line` says the headline here.
func has_progress() -> bool:
	if _save == null or _save.status != SaveFile.Status.OK:
		return false
	return _save.best_s >= 0.0 or not _save.rescued.is_empty()


## Read-only, and tolerant: a save that is missing, corrupt or from a newer
## build all come back the same way here -- no best to show. The menu is not
## the place to explain a save error, but it does not pretend the file was
## fine either.
func _best_line() -> String:
	if _save.status == SaveFile.Status.OK and _save.best_s >= 0.0:
		return "best clear   %5.2f s" % _save.best_s
	if _save.status == SaveFile.Status.NEWER:
		return "save is from a newer build"
	if _save.status == SaveFile.Status.CORRUPT:
		return "save unreadable"
	return "no clear yet"


func start() -> void:
	get_tree().change_scene_to_file(ROOM_SCENE)


## First press arms, second press erases and enters. §7.1's hall is the
## game's progress bar, so emptying it is the whole of "new game" -- there
## is no other progress to throw away, and the best clear is deliberately
## not thrown away with it.
func new_game() -> void:
	if not _confirming:
		_arm()
		return
	var result := SaveFile.new(save_path).erase_rescued()
	if result.status != SaveFile.Status.OK:
		# RULE 3: warn and stay playable. A newer file is refused rather
		# than erased, and the player is told why instead of being
		# dropped into a hall that will not match the file.
		_disarm()
		_note.visible = true
		_note.text = "nothing erased -- " + result.message
		push_warning("[menu] new game: %s" % result.message)
		return
	get_tree().change_scene_to_file(ROOM_SCENE)


## Public so a test can read the state rather than the button's text.
func confirming() -> bool:
	return _confirming


func _arm() -> void:
	_confirming = true
	_new_game.text = CONFIRM_TEXT
	_note.text = CONFIRM_NOTE
	_note.visible = true


func _disarm() -> void:
	_confirming = false
	_new_game.text = NEW_GAME_TEXT
	_note.text = ""
	_note.visible = false


## ESC backs out of the confirmation. It does nothing else here -- the
## title screen is the bottom of the stack and there is nowhere to go.
func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel") or not _confirming:
		return
	get_viewport().set_input_as_handled()
	_disarm()


func quit() -> void:
	get_tree().quit()
