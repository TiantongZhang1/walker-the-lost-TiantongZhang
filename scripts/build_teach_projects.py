#!/usr/bin/env python3
"""Write teach/solution/ and teach/starter/ from one source of truth.

    python -X utf8 scripts/build_teach_projects.py

**Why a generator and not two folders.** Assignment 9 asks for a starter and
a solution whose exercise checks are the same checks, and for every check to
PASS on one and FAIL on the other. Two hand-maintained trees make that an
act of discipline; one generator makes it arithmetic:

  * `teach/starter/tests/<check>.gd` and `teach/solution/tests/<check>.gd`
    are written from the same string, so they are byte-identical and
    `CLAUDE.md` can assert it;
  * the ONLY difference between the two projects is the STUBS table below.
    `git diff --no-index teach/solution teach/starter` is the exercise list;
  * the thing the assignment warns about — "solution code copied into the
    starter so the checks behave" — is not a mistake you can make here. It
    would have to be a deliberate edit to this file.

**This is a packaging tool, not a learner's tool.** A learner edits
`teach/starter/` and their edits are theirs. Re-running this overwrites
them, which is why `teach/TUTORIAL.md` never tells anyone to run it.

**The behaviour tree is copied, not reimplemented.** `godot/features/enemy/
bt/*.gd` is already game-independent — it imports nothing, knows about no
scene, and takes the agent as an opaque context. The six files land in both
projects unchanged, and that is the point the tutorial makes about why a
behaviour tree is worth the ceremony.
"""
from __future__ import annotations

import filecmp
import pathlib
import shutil
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
BT_SRC = ROOT / "godot/features/enemy/bt"
TEACH = ROOT / "teach"

PROJECT_GODOT = """; Written by scripts/build_teach_projects.py. Edit the generator.
config_version=5

[application]

config/name="{name}"
run/main_scene="res://arena.tscn"
config/features=PackedStringArray("4.7", "Forward Plus")

[display]

window/size/viewport_width=480
window/size/viewport_height=270
window/size/window_width_override=960
window/size/window_height_override=540
window/stretch/mode="canvas_items"

[rendering]

textures/canvas_textures/default_texture_filter=0
environment/defaults/default_clear_color=Color(0.1, 0.1, 0.12, 1)
"""

HAZARD = '''class_name Hazard
extends Node2D

## A floor hazard that announces itself before it fires. Greybox: one
## ColorRect and a timer.
##
## It is the teaching project's stand-in for The Lost's spike trap, and it
## keeps the one property that makes the trap interesting: **the TARGET arms
## it, not the agent.** So the hazard the agent has to wait out is one the
## thing it is chasing just walked over, and the interesting behaviour is
## not scripted anywhere.

signal fired

enum State { IDLE, WARNING, FIRING, COOLDOWN }

const WARN_SECONDS := 0.40
const FIRE_SECONDS := 0.18
const COOLDOWN_SECONDS := 0.60
const HALF_WIDTH := 10.0
const DETECT_HALF_WIDTH := 26.0

var state := State.IDLE

var _elapsed := 0.0

@onready var _plate: ColorRect = $Plate


func _process(delta: float) -> void:
	_elapsed += delta
	match state:
		State.WARNING:
			_plate.color = Color(0.85, 0.45, 0.2)
			if _elapsed >= WARN_SECONDS:
				_enter(State.FIRING)
		State.FIRING:
			_plate.color = Color(0.9, 0.2, 0.15)
			if _elapsed >= FIRE_SECONDS:
				_enter(State.COOLDOWN)
		State.COOLDOWN:
			_plate.color = Color(0.35, 0.35, 0.38)
			if _elapsed >= COOLDOWN_SECONDS:
				_enter(State.IDLE)
		State.IDLE:
			_plate.color = Color(0.5, 0.5, 0.54)


func _enter(next: State) -> void:
	state = next
	_elapsed = 0.0
	if next == State.FIRING:
		fired.emit()


## Called by the arena every frame with the target's x. The hazard arms when
## the TARGET is over it and is already busy otherwise.
func notice(target_x: float) -> void:
	if state != State.IDLE:
		return
	if absf(target_x - global_position.x) <= DETECT_HALF_WIDTH:
		_enter(State.WARNING)


## True while standing here hurts.
func is_lethal_at(x: float) -> bool:
	return state == State.FIRING and absf(x - global_position.x) <= HALF_WIDTH
'''

TARGET = '''class_name Target
extends Node2D

## The thing the agent chases. Greybox: a blue rectangle that the scenario
## moves. It has no behaviour of its own on purpose — every exercise is
## about the AGENT, and a target that made its own decisions would make
## every check depend on two trees instead of one.

var health := 5


func take_damage(amount: int) -> void:
	health = maxi(health - amount, 0)
'''

AGENT = '''class_name Agent
extends CharacterBody2D

## A greybox agent decided by a behaviour tree. The tree in `bt/` is copied
## unchanged from the game this came out of; everything below is the part
## that knows about THIS world.
##
## Read `_build_tree()` first. It is the whole design in twelve lines, and
## the order of the root Selector's children is the agent's priority.

signal damaged

const SPEED := 56.0
const GRAVITY := 900.0

const POST_WEST := 80.0
const POST_EAST := 200.0
const POST_EPS := 2.0
const DWELL_SECONDS := 0.50
const DWELL_JITTER := 0.15

const SIGHT_PX := 72.0
const STRIKE_PX := 16.0
const STRIKE_ACTIVE := 0.100
const STRIKE_COOLDOWN := 0.800
const HAZARD_LOOKAHEAD_PX := 40.0
const HAZARD_BEHIND_SLACK := 8.0

## One decision every DECISION_FRAMES physics frames. Counted in FRAMES, not
## in accumulated delta: an accumulator drifts, and a drifting decision
## interval makes a seeded run stop being reproducible.
const DECISION_FRAMES := 6
const MAX_HEALTH := 3

@export var rng_seed: int = 20261128
@export var start_facing: int = 1

var health := MAX_HEALTH
var facing := 1

## Written by BTNode.run(), read by the checks. Cleared every decision, so
## bt_trace[0] is the root on every tick or the tree is not re-entrant.
var bt_trace: PackedStringArray = []
var bt_status: Dictionary = {}
var decisions := 0

var _rng := RandomNumberGenerator.new()
var _root: BTNode
var _frames_since_decision := 0
var _dwell_left := 0.0
var _strike_left := 0.0
var _cooldown_left := 0.0
var _move_dir := 0.0
var _hazards: Array[Hazard] = []
var _target: Target = null


func _ready() -> void:
	_rng.seed = rng_seed
	facing = 1 if start_facing >= 0 else -1
	_root = _build_tree()
	_find_world()


## THE TREE.
##
## A Selector runs its children in order and stops at the first one that
## does not FAIL. So this reads as a priority list, top to bottom:
##
##   survive  — if a hazard ahead is live, stand still.
##   fight    — if the target is in sight, close and strike.
##   Patrol   — otherwise, walk the beat.
##
## Exercise E3 is about the first two lines of that list.
func _build_tree() -> BTNode:
	return BTSelector.new(&"root", [
{TREE_SURVIVE_FIGHT}
		BTAction.new(&"Patrol", _patrol),
	])


func _survive_branch() -> BTNode:
	return BTSequence.new(&"survive", [
		BTCondition.new(&"HazardAhead", _hazard_ahead),
		BTAction.new(&"KeepClear", _keep_clear),
	])


func _fight_branch() -> BTNode:
	return BTSequence.new(&"fight", [
		BTCondition.new(&"TargetInSight", _target_in_sight),
		BTSelector.new(&"engage", [
			BTSequence.new(&"in range", [
				BTCondition.new(&"TargetInStrikeRange", _target_in_strike_range),
				BTAction.new(&"Strike", _strike),
			]),
			BTAction.new(&"MoveToTarget", _move_to_target),
		]),
	])


func _find_world() -> void:
	_hazards.clear()
	_target = null
	var stack: Array[Node] = [_scene_root()]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		if node is Hazard:
			_hazards.append(node)
		elif node is Target and _target == null:
			_target = node
		for child in node.get_children():
			stack.append(child)
	for hazard in _hazards:
		if not hazard.fired.is_connected(_on_hazard_fired):
			hazard.fired.connect(_on_hazard_fired.bind(hazard))


## Not get_tree().current_scene: that is null for a scene a check
## instantiated itself, which is how every check here builds its world.
func _scene_root() -> Node:
	var node: Node = self
	while node.get_parent() != null and node.get_parent() != get_tree().root:
		node = node.get_parent()
	return node


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	else:
		velocity.y = 0.0

	_strike_left = maxf(_strike_left - delta, 0.0)
	_cooldown_left = maxf(_cooldown_left - delta, 0.0)
	_dwell_left = maxf(_dwell_left - delta, 0.0)

	if health > 0:
		_frames_since_decision += 1
		if _frames_since_decision >= DECISION_FRAMES:
			_decide()
	else:
		_move_dir = 0.0

	velocity.x = _move_dir * SPEED
	move_and_slide()
	if _strike_left > 0.0 and _target != null \\
			and global_position.distance_to(_target.global_position) <= STRIKE_PX:
		_target.take_damage(1)


func _decide() -> void:
	_frames_since_decision = 0
	bt_trace.clear()
	bt_status.clear()
	_root.run(self)
	decisions += 1


# ---------------------------------------------------------------- conditions

func _hazard_ahead(_ctx) -> bool:
	for hazard in _hazards:
		var dx: float = hazard.global_position.x - global_position.x
		if dx * float(facing) < -HAZARD_BEHIND_SLACK:
			continue
		if absf(dx) > HAZARD_LOOKAHEAD_PX:
			continue
		if hazard.state == Hazard.State.WARNING \\
				or hazard.state == Hazard.State.FIRING:
			return true
	return false


{TARGET_IN_SIGHT}

func _target_in_strike_range(_ctx) -> bool:
	if _target == null:
		return false
	return global_position.distance_to(_target.global_position) <= STRIKE_PX


# ------------------------------------------------------------------- actions

## Stand still -- unless standing still is the problem.
##
## The hazard cycles, and during its cooldown nothing is live, so the agent
## advances. 0.60 s at 56 px/s is 33 px, which is enough to be standing ON
## the plate when it re-arms. Holding there is being hit by the thing this
## branch exists to avoid. So: step off, then stand.
func _keep_clear(_ctx) -> BTNode.Status:
	for hazard in _hazards:
		if hazard.state != Hazard.State.WARNING \
				and hazard.state != Hazard.State.FIRING:
			continue
		var dx: float = global_position.x - hazard.global_position.x
		if absf(dx) <= Hazard.HALF_WIDTH + 2.0:
			_move_dir = signf(dx) if not is_zero_approx(dx) else -float(facing)
			return BTNode.Status.RUNNING
	_move_dir = 0.0
	return BTNode.Status.RUNNING


func _strike(_ctx) -> BTNode.Status:
	_move_dir = 0.0
	if _strike_left > 0.0:
		return BTNode.Status.RUNNING
	if _cooldown_left > 0.0:
		return BTNode.Status.FAILURE
	_strike_left = STRIKE_ACTIVE
	_cooldown_left = STRIKE_COOLDOWN
	return BTNode.Status.RUNNING


func _move_to_target(_ctx) -> BTNode.Status:
	if _target == null:
		return BTNode.Status.FAILURE
	var dx: float = _target.global_position.x - global_position.x
	if absf(dx) <= STRIKE_PX:
		_move_dir = 0.0
		return BTNode.Status.SUCCESS
	facing = 1 if dx > 0.0 else -1
	_move_dir = float(facing)
	return BTNode.Status.RUNNING


func _patrol(_ctx) -> BTNode.Status:
	if _dwell_left > 0.0:
		_move_dir = 0.0
		return BTNode.Status.RUNNING
	var target_x: float = POST_EAST if facing > 0 else POST_WEST
	var to_target: float = target_x - global_position.x
	if absf(to_target) <= POST_EPS:
		facing = -facing
		_dwell_left = DWELL_SECONDS + _rng.randf_range(-DWELL_JITTER, DWELL_JITTER)
		_move_dir = 0.0
		return BTNode.Status.RUNNING
	_move_dir = signf(to_target)
	facing = int(_move_dir)
	return BTNode.Status.RUNNING


# -------------------------------------------------------------------- damage

func take_damage(amount: int) -> void:
	if health <= 0:
		return
	health = maxi(health - amount, 0)
	damaged.emit()
	if health == 0:
		_move_dir = 0.0
		velocity.x = 0.0


func _on_hazard_fired(hazard: Hazard) -> void:
	if health <= 0:
		return
	if hazard.is_lethal_at(global_position.x):
		take_damage(1)
'''

TREE_SOLUTION = """		_survive_branch(),
		_fight_branch(),"""
TREE_STARTER = """		# EXERCISE E3. Both branches below are correct on their own.
		# Nothing in this file is broken. Read the order.
		_fight_branch(),
		_survive_branch(),"""

SIGHT_SOLUTION = '''## E2's answer. A condition READS. Notice what is not here: no velocity, no
## facing, no _move_dir. By the time this has computed `dx` it is one line
## from turning the agent to face the target, and that line belongs in
## MoveToTarget — the node the Selector will choose when this returns true.
func _target_in_sight(_ctx) -> bool:
	if _target == null:
		return false
	if global_position.distance_to(_target.global_position) > SIGHT_PX:
		return false
	return (_target.global_position.x - global_position.x) * float(facing) >= 0.0'''

SIGHT_STARTER = '''## EXERCISE E2. Replace the body.
##
## Return true when the target is within SIGHT_PX of this agent AND on the
## side the agent is facing. `facing` is +1 for east and -1 for west.
##
## It parses and runs as it stands, so the arena opens and the agent
## patrols; it just never sees anything.
func _target_in_sight(_ctx) -> bool:
	return false'''

ARENA = '''[gd_scene load_steps=8 format=3]

[ext_resource type="Script" path="res://agent.gd" id="1_agent"]
[ext_resource type="Script" path="res://target.gd" id="2_target"]
[ext_resource type="Script" path="res://hazard.gd" id="3_hazard"]
[ext_resource type="Script" path="res://arena.gd" id="4_arena"]

[sub_resource type="RectangleShape2D" id="RectangleShape2D_floor"]
size = Vector2(480, 40)

[sub_resource type="RectangleShape2D" id="RectangleShape2D_body"]
size = Vector2(12, 24)

[sub_resource type="RectangleShape2D" id="RectangleShape2D_pillar"]
size = Vector2(8, 40)

[node name="Arena" type="Node2D"]
script = ExtResource("4_arena")

[node name="Floor" type="StaticBody2D" parent="."]
position = Vector2(240, 180)
collision_layer = 1

[node name="Plate" type="ColorRect" parent="Floor"]
offset_left = -240.0
offset_top = -20.0
offset_right = 240.0
offset_bottom = 20.0
color = Color(0.17, 0.18, 0.2, 1)

[node name="CollisionShape2D" type="CollisionShape2D" parent="Floor"]
shape = SubResource("RectangleShape2D_floor")

[node name="Pillar" type="StaticBody2D" parent="."]
position = Vector2(300, 140)
collision_layer = 1
visible = false

[node name="Plate" type="ColorRect" parent="Pillar"]
offset_left = -4.0
offset_top = -20.0
offset_right = 4.0
offset_bottom = 20.0
color = Color(0.3, 0.31, 0.34, 1)

[node name="CollisionShape2D" type="CollisionShape2D" parent="Pillar"]
shape = SubResource("RectangleShape2D_pillar")

[node name="Hazard" type="Node2D" parent="."]
position = Vector2(160, 158)
script = ExtResource("3_hazard")

[node name="Plate" type="ColorRect" parent="Hazard"]
offset_left = -10.0
offset_top = -2.0
offset_right = 10.0
offset_bottom = 2.0
color = Color(0.5, 0.5, 0.54, 1)

[node name="Agent" type="CharacterBody2D" parent="."]
position = Vector2(100, 120)
collision_layer = 4
collision_mask = 1
script = ExtResource("1_agent")

[node name="Plate" type="ColorRect" parent="Agent"]
offset_left = -6.0
offset_top = -12.0
offset_right = 6.0
offset_bottom = 12.0
color = Color(0.68, 0.42, 0.3, 1)

[node name="CollisionShape2D" type="CollisionShape2D" parent="Agent"]
shape = SubResource("RectangleShape2D_body")

[node name="Target" type="Node2D" parent="."]
position = Vector2(400, 148)
script = ExtResource("2_target")

[node name="Plate" type="ColorRect" parent="Target"]
offset_left = -5.0
offset_top = -12.0
offset_right = 5.0
offset_bottom = 12.0
color = Color(0.4, 0.55, 0.78, 1)
'''

ARENA_GD = '''extends Node2D

## The arena: a floor, an agent, a target, a hazard and a pillar.
##
## Its only job is the one thing a scenario has to do every frame — tell the
## hazards where the target is, so that the TARGET arms them. That is the
## property worth keeping from the game this came out of: the hazard the
## agent must wait out is one the thing it is chasing just walked over.
##
## The pillar starts hidden and disabled. It is for the tutorial's closing
## challenge, which is occlusion.

@onready var target: Target = $Target


func _physics_process(_delta: float) -> void:
	if target == null:
		return
	for child in get_children():
		if child is Hazard:
			child.notice(target.global_position.x)
'''


def check_source(text: str, name: str) -> str:
	if "{TREE_SURVIVE_FIGHT}" in text or "{TARGET_IN_SIGHT}" in text:
		sys.exit("%s still has an unfilled placeholder" % name)
	return text


def write(path: pathlib.Path, text: str) -> None:
	path.parent.mkdir(parents=True, exist_ok=True)
	path.write_text(text, encoding="utf-8", newline="\n")


def build(flavour: str, tests: dict[str, str]) -> None:
	out = TEACH / flavour
	if out.exists():
		shutil.rmtree(out)
	name = "bt-%s" % flavour
	write(out / "project.godot", PROJECT_GODOT.format(name=name))

	(out / "bt").mkdir(parents=True, exist_ok=True)
	for src in sorted(BT_SRC.glob("*.gd")):
		shutil.copy2(src, out / "bt" / src.name)

	agent = AGENT.replace("{TREE_SURVIVE_FIGHT}",
		TREE_SOLUTION if flavour == "solution" else TREE_STARTER)
	agent = agent.replace("{TARGET_IN_SIGHT}",
		SIGHT_SOLUTION if flavour == "solution" else SIGHT_STARTER)
	write(out / "agent.gd", check_source(agent, "agent.gd"))
	write(out / "target.gd", TARGET)
	write(out / "hazard.gd", HAZARD)
	write(out / "arena.gd", ARENA_GD)
	write(out / "arena.tscn", ARENA)

	# E1's stubs live in the composites themselves, so they are applied to
	# the COPIES and the game's own files are never touched.
	if flavour == "starter":
		write(out / "bt/bt_sequence.gd", SEQUENCE_STARTER)
		write(out / "bt/bt_selector.gd", SELECTOR_STARTER)

	for filename, body in tests.items():
		write(out / "tests" / filename, body)


SEQUENCE_STARTER = '''class_name BTSequence
extends BTComposite

## EXERCISE E1a. Replace the body of tick().
##
## A Sequence runs its children in order and stops at the first one that is
## NOT SUCCESS, returning that child's status. If every child succeeded, it
## returns SUCCESS. An AND.
##
## Call `child.run(ctx)`, not `child.tick(ctx)`: `run` is what records the
## trace the checks read.
##
## As it stands it parses, runs, and claims everything worked.


func tick(ctx) -> Status:
	for child in children:
		child.run(ctx)
	return Status.SUCCESS
'''

SELECTOR_STARTER = '''class_name BTSelector
extends BTComposite

## EXERCISE E1b. Replace the body of tick().
##
## A Selector runs its children in order and stops at the first one that is
## NOT FAILURE, returning that child's status. If every child failed, it
## returns FAILURE. An OR, and a priority list.
##
## Call `child.run(ctx)`, not `child.tick(ctx)`.
##
## As it stands it runs every child every tick, which means the lowest
## branch in the tree acts at the same time as the highest one.


func tick(ctx) -> Status:
	for child in children:
		child.run(ctx)
	return Status.SUCCESS
'''


def main() -> int:
	if not BT_SRC.is_dir():
		sys.exit("no %s - build the game's tree first" % BT_SRC)
	from teach_checks import CHECKS  # noqa: E402  (kept beside this file)
	for flavour in ("solution", "starter"):
		build(flavour, CHECKS)
		print("  wrote teach/%s/  (%d bt files, %d checks)"
			  % (flavour, len(list(BT_SRC.glob("*.gd"))), len(CHECKS)))

	# The thing CLAUDE.md asserts, asserted here too: a check is the SAME
	# check in both projects. If these ever differ, an exercise is being
	# graded against two different questions.
	bad = []
	for name in CHECKS:
		a = TEACH / "solution/tests" / name
		b = TEACH / "starter/tests" / name
		if not filecmp.cmp(a, b, shallow=False):
			bad.append(name)
	if bad:
		sys.exit("checks differ between the projects: %s" % ", ".join(bad))
	print("  every check is byte-identical in both projects")
	print("  now re-import both, or `Agent` is not a type:")
	for flavour in ("solution", "starter"):
		print("    godot --headless --path teach/%s --import" % flavour)
	return 0


if __name__ == "__main__":
	sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
	raise SystemExit(main())
