class_name BTSelector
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
