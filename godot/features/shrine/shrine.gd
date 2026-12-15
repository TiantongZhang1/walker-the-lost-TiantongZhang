class_name Shrine
extends Node2D

## The hall you come home to. Three people are already in it and four
## places are reserved.
##
## The design document builds this room out of four sentences, and all four
## are load-bearing:
##
## > §2, [decided]: "the game has two progress bars and only one of them is
## > in the UI. The visible one is floors cleared. **The invisible one is
## > how many people are standing in the room you come home to.**"
## >
## > §2: "Four silhouettes are ghosted into the hall from the first minute
## > of the game, so the player can see how many are still missing before
## > they know who any of them are."
## >
## > §7.1: "The Shrine starts with three people and four grey outlines...
## > The player is playing to walk back into a room that has changed."
## >
## > §8: "The hall is drawn from one fixed camera position that never
## > changes for the whole game, so the only thing that differs between
## > visits is the number of people standing in it."
##
## [b]So this file draws no counter, and `test_shrine.gd` asserts that it
## draws no counter.[/b] There is no `CanvasLayer` in `shrine.tscn`, no
## label saying "1 / 4", and no line of dialogue announcing a rescue. The
## room is the readout. That is the one thing about the Shrine the document
## states twice and marks [decided], and it is the easiest thing in this
## feature to accidentally undo by adding a helpful HUD.
##
## [b]The camera does not move, and it is not a `FollowCamera`.[/b] §8
## makes the fixed camera a *graphics* decision -- two visits are
## comparable only if they are the same photograph. The floor's camera
## follows the player; this one is nailed down, and the suite checks that
## it is still where it was put after the player has walked across the room.
##
## [b]It reads the save file directly, the way `menu.gd` does.[/b]
## `Progress` lives in `main.tscn` and has never been in this scene.
## Reading is safe from anywhere; writing is not, and nothing here writes.

## The hall's own save path, and the reason it is a variable rather than a
## constant is the reason `Progress.save_path` is: a test must be able to
## point this somewhere that is not the player's real `user://`. Empty
## means read nothing, which is a hall with four outlines.
@export var save_path: String = ""
## The floor this hall descends to. One floor exists.
@export var floor_scene: String = "res://game/main.tscn"
## The title screen. The hall has no pause menu, so this is the only way
## back out of the game from here.
@export var menu_scene: String = "res://game/menu.tscn"

## Which predecessors are home, as read at `_ready`. Read by tests.
var rescued: Array[int] = []
## What the save layer said, verbatim, for the same reason `Progress` keeps
## it: a failure that is invisible is a failure nobody fixes.
var last_message := "no save path set"

@onready var _slots: Node2D = $Places
@onready var _stair: Area2D = $Stair
@onready var _prompt: Label = $Stair/Prompt
@onready var _box: DialogueBox = $DialogueBox
@onready var _player: Player = $Player

## Every `Talker` in the hall, in scene order -- left to right, residents
## then reserved places. Collected once by walking the tree rather than
## listed here, for `place_count()`'s reason: the thing the player can
## walk up to is the thing a test counts.
var _talkers: Array[Talker] = []

## Which weapon the player is carrying. Read from the save, changed by the
## blacksmith, and never `""` -- a file with no choice recorded means the
## player is holding [method WeaponRack.first], which is what they walked
## in with. The save keeps the key absent in that case; this does not keep
## the ambiguity.
var weapon_id := ""

## Texture per predecessor index, in floor order.
##
## [b]A10 run 14 filled the three nulls.[/b] Until it did, this array held
## one texture and three `null`s, and a null kept the outline showing --
## which was the honest readout of a game with one floor in it. The hall
## could show one of four and never four of four, and `CHANGE-BRIEF.md`
## §9.0.10 said so in those words rather than hiding it.
##
## The four are the same figure in four palettes, drawn by
## `tools/make_boss_sprites.py`, which asserts that all four have their
## feet on row 27 and that no two of them are the same picture. Both of
## those matter here and nowhere else: this is the one room that stands
## all four of them side by side under one camera that never moves.
const FACES: Array[Texture2D] = [
	preload("res://assets/sprites/guard_human.png"),
	preload("res://assets/sprites/boss_human_02.png"),
	preload("res://assets/sprites/boss_human_03.png"),
	preload("res://assets/sprites/boss_human_04.png"),
]
const OUTLINE_TEXTURE: Texture2D = preload("res://assets/sprites/outline.png")

## Who runs the anvil. The id is `shrine.tscn`'s, and it is written here
## once rather than compared inline, so the day a second smith appears
## there is one line to look at.
const BLACKSMITH_ID := "blacksmith"


func _ready() -> void:
	_prompt.visible = false
	_talkers = _find_talkers(self)
	reload()


func _find_talkers(node: Node) -> Array[Talker]:
	var found: Array[Talker] = []
	if node is Talker:
		found.append(node)
	for child in node.get_children():
		found.append_array(_find_talkers(child))
	return found


## Re-read the file and re-dress the hall. Public because `shrine_boot.gd`
## hands the path over after `_ready` has already run once with none.
func reload() -> void:
	_read_roster()
	_dress()


func _read_roster() -> void:
	var result := SaveFile.new(save_path).load_best()
	last_message = result.message
	# Every status that is not OK leaves the hall empty, which is the
	# truthful answer: a save we cannot read is not evidence that anybody
	# came home. Rule 3 -- warn and stay playable.
	rescued = result.rescued.duplicate() if result.status == SaveFile.Status.OK \
		else ([] as Array[int])
	# **An unreadable save does not disarm you**, which is the one place
	# this differs from the roster above. An empty hall is the truthful
	# readout of "we cannot prove anybody came home"; an empty hand is not
	# the truthful readout of anything, so a failed read falls back to the
	# weapon every player starts with rather than to nothing.
	var saved: String = result.weapon_id if result.status == SaveFile.Status.OK \
		else ""
	var held := WeaponRack.by_id(saved)
	if held == null:
		held = WeaponRack.first()
	weapon_id = held.id if held != null else ""
	_equip_player()
	if result.status not in [SaveFile.Status.OK, SaveFile.Status.MISSING,
			SaveFile.Status.NO_PATH]:
		push_warning("[shrine] %s" % result.message)


## Put the right picture in each reserved place. Called once; the hall does
## not change while you are standing in it, because the only thing that
## changes it happens on a floor.
func _dress() -> void:
	for i in place_count():
		var slot: Sprite2D = _slots.get_child(i)
		var home: bool = i in rescued and i < FACES.size() and FACES[i] != null
		slot.texture = FACES[i] if home else OUTLINE_TEXTURE
		# The ghost is translucent in its own pixels; a person is not, and
		# `modulate` has to be put back or the rescued one arrives faded.
		slot.modulate = Color.WHITE
		# One roster decides both the picture and the voice. Two reads of
		# `rescued` in two functions is how an outline starts talking.
		var voice: Talker = slot.get_node_or_null(^"Talker")
		if voice != null:
			voice.enabled = home
			voice.set_prompt_visible(false)


## How many reserved places the hall has. Four, from the scene, not from a
## constant here -- §2 says the player counts them, so the thing the player
## counts is the thing a test counts.
func place_count() -> int:
	return _slots.get_child_count()


## How many of them have somebody in them.
func people_home() -> int:
	var n := 0
	for i in place_count():
		if i in rescued and i < FACES.size() and FACES[i] != null:
			n += 1
	return n


## One key, three meanings, and the order between them is decided here
## rather than inside any of the three nodes that could claim it.
##
## §7.2's input table, [decided]: "Interact: open chest, **talk to NPC**,
## use the floor door." In this room two of those three are reachable, so
## the precedence is written out:
##
## 1. a conversation that is already open swallows the key, always;
## 2. otherwise somebody in reach is talked to;
## 3. otherwise the stair is used.
##
## [b]Rule 1 is the one that matters.[/b] Without it, reading the last
## line of the goddess's script while standing on the stair would both
## close the box and load the floor on the same frame. Nobody stands on
## the stair and next to the goddess today -- they are 244 px apart -- but
## the rule costs one line and the bug costs a scene change nobody asked
## for. `test_dialogue.gd` section E stands the fixture in both at once by
## moving the stair, and asserts the order.
func _physics_process(_delta: float) -> void:
	var pressed := Input.is_action_just_pressed("interact")
	if _box.is_open():
		for talker in _talkers:
			talker.set_prompt_visible(false)
		_prompt.visible = false
		if pressed:
			_box.advance()
		return

	var who := talker_in_reach()
	for talker in _talkers:
		talker.set_prompt_visible(talker == who)
	var near := who == null and player_at_stair()
	_prompt.visible = near
	if not pressed:
		return
	if who != null:
		talk_to(who)
	elif near:
		descend()


## `ui_cancel` leaves the game. The hall has no `Overlay` -- that node
## pauses the tree and belongs to a run, and there is no run here -- so
## without this the title screen is unreachable from the Shrine.
## `ui_cancel` leaves the game -- unless somebody is talking, in which
## case it ends the conversation. A player who presses ESC to get out of a
## dialogue box and lands on the title screen has lost their run to a
## reflex, and every game they have ever played taught them that reflex.
func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):
		return
	get_viewport().set_input_as_handled()
	if _box.is_open():
		_box.close()
		return
	to_menu()


func to_menu() -> void:
	get_tree().change_scene_to_file(menu_scene)


## §7.2's input table: "Interact: open chest, talk to NPC, **use the floor
## door**." The same key the chest uses, which is why the chest went first.
func player_at_stair() -> bool:
	for body in _stair.get_overlapping_bodies():
		if body is Player and body.health > 0:
			return true
	return false


## Public so a test can descend without steering a player onto the stair.
func descend() -> void:
	get_tree().change_scene_to_file(floor_scene)


## Who the player is standing next to, or null. Scene order breaks a tie,
## which is left to right; the hall's spacing makes ties impossible, and
## the function is written so that it would still answer if it did not.
func talker_in_reach() -> Talker:
	for talker in _talkers:
		if talker.player_in_reach():
			return talker
	return null


## Start a conversation. The roster is passed in rather than read inside
## `dialogue_lines.gd`, so that file stays a script with no idea where the
## save lives and a test can ask it what anybody says in any state.
func talk_to(talker: Talker) -> void:
	var lines := DialogueLines.lines_for(talker.speaker_id, rescued)
	# **Talking to the blacksmith IS the swap.** §7.3 is the author's own
	# option C -- "a small service plus dialogue, with the weight on the
	# dialogue" -- and this is the whole service: one man, one anvil, and
	# whatever is not in your hands. Putting it behind a second key press
	# is not possible anyway, because an open box swallows `interact`
	# (§9.0.11's rule one), and a second NPC for the same anvil would be a
	# menu with a face.
	#
	# [b]The hand-over goes LAST, and that is not a workaround.[/b] Every
	# script this man has opens with the forge; a smith who says "take
	# this" before hello is a vending machine. It also costs no test
	# expectation -- `test_dialogue.gd` section D asserts the box opens on
	# `lines_for(...)[0]`, which is still true, and `CLAUDE.md` forbids
	# moving an expectation without a dated exception. **The swap itself
	# is not delayed by it**: the player is holding the new weapon on the
	# frame the box opens, blade sprite and all, so the line confirms a
	# change that already happened rather than announcing one to come.
	if talker.speaker_id == BLACKSMITH_ID:
		lines.append_array(_hand_over_next_weapon())
	_box.open(DialogueLines.display_name(talker.speaker_id), lines)


## Swap to the next weapon round the rack, equip it, write it down, and
## answer with what the blacksmith says about it.
##
## [b]The order matters and it is the save layer's own rule 2 inverted.[/b]
## The player is equipped BEFORE the write, because the write can fail --
## a newer file, an unwritable disk -- and rule 3 says warn and stay
## playable. A player who was shown a weapon and then not given it because
## of a disk is the worse failure.
func _hand_over_next_weapon() -> PackedStringArray:
	var next := WeaponRack.next_after(weapon_id)
	if next == null:
		return PackedStringArray()
	weapon_id = next.id
	_equip_player()
	var result := SaveFile.new(save_path).save_weapon(weapon_id)
	last_message = result.message
	if not result.ok() and result.status != SaveFile.Status.NO_PATH:
		push_warning("[shrine] %s" % result.message)
	return DialogueLines.weapon_lines(weapon_id)


## Put [member weapon_id] in the hall player's hands. The hall is where a
## weapon is chosen, so the hall is where it is first held -- a player who
## swapped and saw nothing change until the next floor would reasonably
## conclude it had not worked.
func _equip_player() -> void:
	if _player == null:
		return
	var held := WeaponRack.by_id(weapon_id)
	if held != null:
		_player.equip(held)


## The box itself, for tests and for nothing else in the game -- `shrine.gd`
## is the only node that drives it.
func dialogue() -> DialogueBox:
	return _box


## Every talker in the hall, reserved places included, switched on or not.
func talkers() -> Array[Talker]:
	return _talkers.duplicate()
