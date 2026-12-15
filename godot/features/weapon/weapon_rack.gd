class_name WeaponRack
extends RefCounted
## The roster of weapons, in the order the blacksmith hands them over.
##
## [b]One list, three consumers.[/b] `save_file.gd` validates an id against
## it, `shrine.gd` cycles through it, and `player.gd` is handed whatever
## comes out. Two copies of this list is how a weapon gets saved that the
## game cannot load -- §9.0.16 named "one number, two consumers" as this
## repository's recurring fault, and a list is a number with more places to
## go wrong.
##
## [b]The order is the cycle.[/b] `next_after()` wraps, so with two weapons
## talking to the blacksmith toggles, and with a third it rotates. Nothing
## else decides what "the next one" means.

const PATHS: Array[String] = [
	"res://features/weapon/sword.tres",
	"res://features/weapon/staff.tres",
]


## Every weapon, loaded. `load` rather than `preload` so this file can be
## read by a tool script that is not running the game.
static func all() -> Array[Weapon]:
	var out: Array[Weapon] = []
	for path in PATHS:
		var w := load(path) as Weapon
		if w != null:
			out.append(w)
	return out


## Every id, in rack order. What `save_file.gd` checks a file against.
static func ids() -> PackedStringArray:
	var out := PackedStringArray()
	for w in all():
		out.append(w.id)
	return out


## The weapon with this id, or `null`. An unknown id is NOT quietly turned
## into the default here: the caller decides what to do about it, because
## "the save named a weapon we do not have" and "nobody has chosen yet" are
## different facts and only one of them is worth a warning.
static func by_id(id: String) -> Weapon:
	for w in all():
		if w.id == id:
			return w
	return null


## The first weapon -- what a player who has never met the blacksmith
## carries. Kept here rather than in `player.gd` so the rack's order is the
## only thing that decides it.
static func first() -> Weapon:
	var every := all()
	return every[0] if not every.is_empty() else null


## The next weapon round the ring. An unknown id answers [method first],
## which is the only answer that cannot strand a player holding nothing.
static func next_after(id: String) -> Weapon:
	var every := all()
	if every.is_empty():
		return null
	for i in every.size():
		if every[i].id == id:
			return every[(i + 1) % every.size()]
	return every[0]
