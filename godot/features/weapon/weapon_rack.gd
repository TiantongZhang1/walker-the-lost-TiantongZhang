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
##
## [b]A10 run 20: [constant PATHS] is the list of LINES, not of blades.[/b]
## The author asked for two upgrades on the sword -- longer after floor
## one, throwing the cut after floor three -- and the obvious way to build
## that is three entries here. It would have been wrong twice over: the
## blacksmith's swap would have become a four-way rotation through things
## that are the same weapon, and `save_file.gd` validates the saved id
## against [method ids], so every tier would have become a value a save
## file could hold and a thing the loader has to have an opinion about.
##
## **So a tier is not an id.** All three blades carry `id = "sword"`, they
## are listed in [constant SWORD_LINE] and not in [constant PATHS], and
## [method ids] is unchanged: the file holds which LINE you chose, and
## which blade on it, as two separate facts.
##
## [b]A10 run 21: the upgrade moved to the merchant and became something
## you collect.[/b] So there are now two tiers and they are different
## questions. [method tier_for] is what the ROSTER has earned -- derived,
## never stored, exactly as run 20 left it. What the player is actually
## holding is what the merchant has handed over, which the save file does
## hold, because "has he been to see him yet" is not derivable from
## anything else. [method held] takes that one.

## The id of the line the blacksmith reforges. Written once rather than
## compared inline, the way `shrine.gd` keeps `BLACKSMITH_ID`.
const SWORD_ID := "sword"

const PATHS: Array[String] = [
	"res://features/weapon/sword.tres",
	"res://features/weapon/staff.tres",
]

## The sword line, shortest first. `SWORD_LINE[0]` is `PATHS[0]`, which is
## what makes tier zero the shipped sword rather than a copy of it.
const SWORD_LINE: Array[String] = [
	"res://features/weapon/sword.tres",
	"res://features/weapon/sword_long.tres",
	"res://features/weapon/sword_keen.tres",
]

## Which arrival pays for which blade, as a FLOOR INDEX and not a head
## count: §3's descent gate means the four are met in floor order, so "the
## first one is home" and "floor one is behind you" are the same fact.
##
## The author's instruction is this array: *the first upgrade is after
## clearing floor one, the second after clearing floor three.* `-1` is the
## blade you walk in with, which nobody has to earn.
const TIER_AFTER: Array[int] = [-1, 0, 2]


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


## How far down the sword line this roster has EARNED. Not what the
## player is carrying -- see [method held] and run 21's note in the header.
##
## [b]No save field holds this one.[/b] §9.0.14 settled the same question
## for the floor you are on -- "the number of predecessors already home is
## the floor you are on ... which is the whole reason not to add
## `current_floor` beside it" -- and this is that question asked about the
## anvil instead of the stair. A roster that cannot be read earns tier
## zero, which is the truthful answer rather than a generous one.
##
## `DialogueLines.newest_home` is the one function in this project that
## turns a roster into a depth, and it is called rather than copied. A
## second way of asking how deep the rescues have got is how the blade and
## the merchant's own script come to disagree about what he has done.
static func tier_for(rescued: Array[int]) -> int:
	var deep := DialogueLines.newest_home(rescued)
	var tier := 0
	for i in TIER_AFTER.size():
		if deep >= TIER_AFTER[i]:
			tier = i
	return tier


## The blade on the sword line at [param tier], clamped to what exists.
## A line this file does not reforge answers [method by_id] at every tier,
## which is the staff: there is one of it and it never changes.
static func at_tier(id: String, tier: int) -> Weapon:
	var base := by_id(id)
	if base == null or id != SWORD_ID:
		return base
	var i: int = clampi(tier, 0, SWORD_LINE.size() - 1)
	return load(SWORD_LINE[i]) as Weapon


## The last tier this build can forge. The ceiling `save_file.gd` checks a
## file against, read off the list rather than typed beside it.
static func top_tier() -> int:
	return SWORD_LINE.size() - 1


## What somebody with this save is actually holding: the line they chose,
## at the tier the merchant has handed over. **The one function the two
## equip sites call** -- `game/main.gd` on the floor and `shrine.gd` in
## the hall -- so the hand you walk down with is the hand you walked up
## with.
##
## [b]It takes the CLAIMED tier, not the roster.[/b] Run 20 passed the
## roster here and derived the tier inside; run 21 moved the upgrade to
## the merchant, so an earned tier the player has not collected must not
## appear in their hands on the way down. The caller reads the file; this
## answers what the file says.
##
## `null` for an id this build does not have, exactly like [method by_id]:
## "the save named a weapon we do not have" and "nobody has chosen yet"
## are different facts and the caller owns the difference.
static func held(id: String, tier: int) -> Weapon:
	return at_tier(id, tier)


## [method first], at a claimed tier. What a player whose save names no
## weapon is carrying.
static func first_at(tier: int) -> Weapon:
	var start := first()
	if start == null:
		return null
	return at_tier(start.id, tier)
