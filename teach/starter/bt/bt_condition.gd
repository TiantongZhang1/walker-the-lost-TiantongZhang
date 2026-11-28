class_name BTCondition
extends BTNode

## A leaf that answers a question about the world. SUCCESS for yes, FAILURE
## for no, and never RUNNING: a question is answered on the tick it is asked.
##
## [b]A condition reads. It does not act.[/b] The temptation is real — by the
## time `PlayerInSight` has computed the direction to the player it is one
## line from turning the guard to face them — and taking it breaks the tree
## in a way that is hard to see: the guard acts on a branch the Selector may
## be about to reject, one tick before the action that was supposed to do it.
##
## Nothing here enforces that. The predicate is a [Callable] and a Callable
## can do anything. It is enforced by `test_guard_bt.gd`, which snapshots
## the world around the tick in which the conditions ran, and by exercise E2,
## whose check fails with a message about it.


var _predicate: Callable


func _init(p_name: StringName, p_predicate: Callable) -> void:
	super(p_name)
	_predicate = p_predicate


func tick(ctx) -> Status:
	return Status.SUCCESS if _predicate.call(ctx) else Status.FAILURE
