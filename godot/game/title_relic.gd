class_name TitleRelic
extends SubViewportContainer
## The title screen's turning relic -- Assignment 3's Blender torch, in the
## shipped build, on the first screen of every session.
##
## WHY THIS EXISTS. A10 asks that every earlier layer be "seen in the full
## session or its removal explained". A3's three glTF assets were carried
## into this repository at tag a5 and have been covered ever since by
## `check_assets_3d.gd` (12 measurements) and `test_materials.gd` -- but the
## only scene that instanced them is `scenes/asset_showcase.tscn`, which no
## part of the game navigates to. The export pack made that visible rather
## than arguable: the three models ship as `.godot/imported/*.scn` because
## `export_filter` is `all_resources`, and the one scene that used them was
## excluded. A megabyte of models nothing loads is not a layer working.
##
## So one of them is here. The torch, not the slime or the trap, because the
## other two have 2D counterparts the player meets in the dungeon and a 3D
## copy of either beside the title would read as the same thing drawn twice.
##
## WHAT THIS IS NOT. It is decoration on a menu and it touches no game
## state: no save, no run, no input. It cannot take focus
## (`focus_mode = FOCUS_NONE`) and it ignores the mouse, so §9.0.13's
## keyboard-only three-button ring is exactly what it was.
##
## THE ONE AUTHORITY RULE. This node writes `Model.rotation.y` and nothing
## else writes it -- the same partition `player_anim.gd` keeps over `Rig`.
## It is a node transform turned on the frame clock, not a clip; CLAUDE.md's
## "clips are resources" rule is about `godot/animations/`, and nothing here
## is a clip.

## Degrees per second. One full turn every 12 s: slow enough to read as
## standing still in a glance and obviously alive if you look at it.
const SPIN_DEG_PER_S := 30.0

@onready var _model: Node3D = $View/Model


func _ready() -> void:
	# A menu is keyboard-only (§9.0.13). A Control that can take focus is a
	# Control the ring can land on.
	focus_mode = Control.FOCUS_NONE
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	if _model != null:
		_model.rotation.y = wrapf(
			_model.rotation.y + deg_to_rad(SPIN_DEG_PER_S) * delta,
			0.0, TAU)


## Read-only, for tests: the turn so far, in degrees, 0 .. 360.
func spin_degrees() -> float:
	if _model == null:
		return -1.0
	return rad_to_deg(_model.rotation.y)
