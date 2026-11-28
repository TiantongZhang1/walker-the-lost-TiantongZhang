class_name Agent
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
		_survive_branch(),
		_fight_branch(),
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
	if _strike_left > 0.0 and _target != null \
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
		if hazard.state == Hazard.State.WARNING \
				or hazard.state == Hazard.State.FIRING:
			return true
	return false


## E2's answer. A condition READS. Notice what is not here: no velocity, no
## facing, no _move_dir. By the time this has computed `dx` it is one line
## from turning the agent to face the target, and that line belongs in
## MoveToTarget — the node the Selector will choose when this returns true.
func _target_in_sight(_ctx) -> bool:
	if _target == null:
		return false
	if global_position.distance_to(_target.global_position) > SIGHT_PX:
		return false
	return (_target.global_position.x - global_position.x) * float(facing) >= 0.0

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
		if hazard.state != Hazard.State.WARNING 				and hazard.state != Hazard.State.FIRING:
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
