class_name BTSequence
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
