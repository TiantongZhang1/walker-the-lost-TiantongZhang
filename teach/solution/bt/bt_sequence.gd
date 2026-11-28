class_name BTSequence
extends BTComposite

## Runs its children in order and stops at the first one that is not SUCCESS,
## returning that child's status. An AND.
##
## The two ways to get this wrong, both of which still "work" most of the
## time:
##
##   * returning SUCCESS after a child FAILED — the branch then runs its
##     later children with its precondition untrue, which looks like a guard
##     chasing nobody;
##   * returning SUCCESS instead of RUNNING when a child is RUNNING — the
##     parent Selector then stops asking this branch, and the half-finished
##     action is abandoned every tick.


func tick(ctx) -> Status:
	for child in children:
		var status: Status = child.run(ctx)
		if status != Status.SUCCESS:
			return status
	return Status.SUCCESS
