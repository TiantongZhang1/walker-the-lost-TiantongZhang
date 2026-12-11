class_name Talker
extends Area2D

## Somebody you can stand next to and press E at.
##
## The reach is an `Area2D` on layer 5 Interactable masking layer 2, which
## is the pair `floor_key.tscn` has carried since run 9 and `chest.tscn`
## and `Stair` since runs 11 and 12. No new layer, no new shape class --
## `CLAUDE.md`'s *Out of scope* list stays intact.
##
## [b]Overlaps are polled, not signalled[/b], the same choice `pickup.gd`
## explains: `body_entered` never fires for a body that was already inside
## the area when the area appeared, and the four reserved places switch
## their talkers on while the player may be standing in one.
##
## [b]A rolling player cannot talk.[/b] `CHANGE-BRIEF.md` §9.0.8 and
## §9.0.9 named this twice already -- i-frames are `collision_layer = 0`,
## so a rolling player is in no area's overlap list. The third sighting is
## recorded here rather than discovered during a demo.

## Which script this one reads. See `dialogue_lines.gd`.
@export var speaker_id: String = ""
## Off means the place is still a ghost. `shrine.gd` writes this in
## `_dress()`, from the same roster that decides the sprite -- one source,
## so an outline that talks is impossible rather than merely unlikely.
@export var enabled: bool = true

@onready var _prompt: Label = $Prompt


func _ready() -> void:
	_prompt.visible = false


## The hall shows at most one prompt at a time, so it tells each talker
## rather than each talker deciding for itself.
func set_prompt_visible(value: bool) -> void:
	_prompt.visible = value and enabled


func prompt_visible() -> bool:
	return _prompt.visible


func player_in_reach() -> bool:
	if not enabled:
		return false
	for body in get_overlapping_bodies():
		if body is Player and body.health > 0:
			return true
	return false
