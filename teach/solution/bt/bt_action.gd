class_name BTAction
extends BTNode

## A leaf that changes something. Its body returns a [enum BTNode.Status]
## rather than a bool, because an action is the only kind of node with a
## real reason to say RUNNING.
##
## [b]Return RUNNING for as long as the decision is still the right one.[/b]
## Not "for as long as I am animating" — for as long as asking this node
## again would give the same answer. `MoveToPlayer` returns RUNNING while it
## still has ground to cover and SUCCESS on the tick it arrives, so the
## Sequence above it advances exactly once, on the tick that matters.
##
## An action that returns SUCCESS the moment it starts is the single most
## common first mistake, and its symptom is not "the action failed". It is a
## guard that twitches: the tree re-enters, the Sequence advances to the next
## child, that child is wrong for the situation, and the next tick undoes it.


var _body: Callable


func _init(p_name: StringName, p_body: Callable) -> void:
	super(p_name)
	_body = p_body


func tick(ctx) -> Status:
	return _body.call(ctx)
