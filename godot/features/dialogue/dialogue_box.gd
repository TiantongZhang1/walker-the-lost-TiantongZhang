class_name DialogueBox
extends Node2D

## One line of somebody's words at the bottom of the hall, advanced with
## the same key that opens a chest.
##
## §4 lists "Dialogue box for hub NPCs" as [proposal]; §7.2's input table
## is [decided] and already assigns "Interact: open chest, [b]talk to
## NPC[/b], use the floor door" to one key. So the box adds no binding --
## `interact` is on E and has been since `CHANGE-BRIEF.md` §9.0.9.
##
## [b]There is no `CanvasLayer` here, and that is the Shrine's fixed
## camera paying for itself.[/b] §8, [decided]: "The hall is drawn from
## one fixed camera position that never changes for the whole game." The
## camera sits at (320, 180) in a 640 x 360 viewport, so hall coordinates
## and screen coordinates are the same numbers, and a box placed in the
## world is a box placed on the screen. `test_shrine.gd` section E counts
## `CanvasLayer`s in the hall and expects zero; this node keeps that true
## rather than asking for the assertion to be relaxed.
##
## [b]It owns no input.[/b] `shrine.gd` decides whether a key press is a
## conversation advancing, a conversation starting, or a stair being used,
## because precedence between those three is a property of the room and
## not of any one of them. This node exposes `open`, `advance`, `close`
## and `is_open()` and does as it is told. Same shape as `Pickup` and
## `Chest`: state here, decisions one level up.

## Emitted when the last line has been read, or when something closes the
## box early. The hall listens so the prompts come back.
signal closed

## -1 means closed. 0 .. lines-1 means that line is on screen. There is no
## separate `is_open` flag, for the reason `player.gd`'s `invulnerable` has
## no backing variable: two mechanisms that can disagree will.
var _index := -1
var _lines := PackedStringArray()
var _speaker := ""

@onready var _panel: ColorRect = $Panel
@onready var _speaker_label: Label = $Panel/Speaker
@onready var _line_label: Label = $Panel/Line
@onready var _more_label: Label = $Panel/More


func _ready() -> void:
	close()


func is_open() -> bool:
	return _index >= 0


## Which line is on screen, counting from zero. -1 when closed.
func line_index() -> int:
	return _index


## How many lines this conversation has. Zero when closed.
func line_count() -> int:
	return _lines.size()


## The words currently on screen. Empty when closed.
func current_line() -> String:
	return "" if not is_open() else _lines[_index]


## Who is talking. Empty when closed.
func speaker() -> String:
	return _speaker


## Start a conversation. An empty script opens nothing -- a box with no
## words in it is a grey rectangle the player cannot dismiss.
func open(who: String, lines: PackedStringArray) -> void:
	if lines.is_empty():
		return
	_speaker = who
	_lines = lines
	_index = 0
	_refresh()


## One key press. Past the last line this closes, which is why the hall
## does not have to know how long the conversation was.
func advance() -> void:
	if not is_open():
		return
	_index += 1
	if _index >= _lines.size():
		close()
	else:
		_refresh()


func close() -> void:
	var was_open := is_open()
	_index = -1
	_lines = PackedStringArray()
	_speaker = ""
	visible = false
	# Blanked rather than left holding the last line. `test_shrine.gd`
	# section E walks every `Label` in the hall and fails on a digit; a
	# closed box that still remembers its words is a label the player
	# cannot see and a test can.
	_speaker_label.text = ""
	_line_label.text = ""
	_more_label.text = ""
	if was_open:
		closed.emit()


func _refresh() -> void:
	visible = true
	_speaker_label.text = _speaker
	_line_label.text = _lines[_index]
	_more_label.text = "E  MORE" if _index + 1 < _lines.size() else "E  DONE"
