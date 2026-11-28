class_name BTComposite
extends BTNode

## A node with children, whose own status is decided by theirs.
##
## [BTSequence] and [BTSelector] differ in exactly one character, and that
## character is the whole lesson:
##
##   Sequence  stops at the first child that is NOT SUCCESS.   (an AND)
##   Selector  stops at the first child that is NOT FAILURE.   (an OR)
##
## Both return the status of the child they stopped at, and both return their
## own default only if they ran out of children. Neither remembers where it
## stopped last time — see [BTNode]'s note on re-entry.

var children: Array[BTNode] = []


func _init(p_name: StringName, p_children: Array[BTNode]) -> void:
	super(p_name)
	assert(not p_children.is_empty(),
		"a composite with no children can only ever return its default, " +
		"which makes the branch above it unreadable: %s" % p_name)
	children = p_children
