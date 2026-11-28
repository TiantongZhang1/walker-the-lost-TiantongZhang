class_name BTSelector
extends BTComposite

## Runs its children in order and stops at the first one that is not FAILURE,
## returning that child's status. An OR, and a priority list.
##
## [b]The order of a Selector's children IS the agent's priority, and nothing
## else in the tree encodes it.[/b] Move `survive` below `fight` and every
## node is still individually correct while the guard walks onto a firing
## trap, because `fight` answered first and the Selector never asked
## `survive`. That is exercise E3.


func tick(ctx) -> Status:
	for child in children:
		var status: Status = child.run(ctx)
		if status != Status.FAILURE:
			return status
	return Status.FAILURE
