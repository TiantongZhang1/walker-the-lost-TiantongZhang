extends Node2D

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
