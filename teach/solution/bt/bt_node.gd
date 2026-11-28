class_name BTNode
extends RefCounted

## One node of a behaviour tree, written from scratch.
##
## Godot 4.7.2 ships no behaviour tree. `ClassDB.class_exists()` was asked on
## 2026-11-28 about `BehaviorTree`, `BehaviourTree`, `BTNode`, `BTComposite`,
## `Blackboard` and `StateMachine`, and a sweep of `ClassDB.get_class_list()`
## for any name containing *behavi*, *blackboard* or *btnode* returned an
## empty list. Everything below is this repository's own.
##
## [b]The whole contract is three statuses and one rule.[/b]
##
## A node is asked [method tick] and answers one of:
##
##   SUCCESS  - I finished, and it worked.
##   FAILURE  - I cannot do this, or the thing I check is not true.
##   RUNNING  - I have started and I am not finished. Ask me again next tick.
##
## The rule is that [b]the tree is re-entered from the root on every decision
## tick[/b]. Nothing remembers which branch ran last. That is what makes a
## behaviour tree different from a state machine, and it is the thing a first
## behaviour tree usually gets wrong: an action that returns SUCCESS the
## moment it starts moving will be left behind the instant the tree re-enters
## and a higher-priority branch answers differently.
##
## `RUNNING` is how a node says "the decision I made last tick is still the
## right one". It is not a progress bar.

enum Status { SUCCESS, FAILURE, RUNNING }

## Printed in the trace and drawn by the debug view. A [StringName] because
## it is compared and used as a dictionary key every tick.
var node_name: StringName = &"BTNode"


func _init(p_name: StringName = &"BTNode") -> void:
	node_name = p_name


## Instrumentation, and then the call. [b]Composites call [method run] on
## their children, never [method tick][/b], so that every visited node lands
## in the trace in visit order.
##
## This is not part of the algorithm. It exists because `test_guard_bt.gd`
## asserts that the first name in every trace is the root — which is how R7,
## "the tree is re-entered from the root", is checked by a machine rather
## than believed — and because the debug view draws the last status of each
## node without the tree knowing a debug view exists.
func run(ctx) -> Status:
	ctx.bt_trace.append(node_name)
	var status: Status = tick(ctx)
	ctx.bt_status[node_name] = status
	return status


## Subclasses implement this. `ctx` is the agent itself: this tree has no
## blackboard, because one object that every leaf can read is one idea fewer
## in a first behaviour tree. A blackboard is the right answer when two
## agents must share what they know, and that is a later problem.
func tick(_ctx) -> Status:
	push_error("BTNode.tick is abstract and was called on '%s'" % node_name)
	return Status.FAILURE
