class_name DialogueLines
extends RefCounted

## Every word anybody in the Shrine says, and the rule that decides which
## words they say.
##
## §7.3 of the design document is [decided] and it is the author's option
## C: the hub NPCs are worth "a small service plus dialogue, [b]with the
## weight on the dialogue[/b]". §4 lists the dialogue box itself as
## [proposal]. So this file is the weight, and `dialogue_box.gd` is the
## furniture it sits on.
##
## [b]The one rule: a line may react to WHO is home. No line may report
## HOW MANY.[/b]
##
## §2 is [decided] twice over -- "two progress bars and only one of them
## is in the UI... the invisible one is how many people are standing in
## the room you come home to" -- and the obvious way to break it is not a
## label. It is the goddess helpfully saying "three of them are still
## down there". That turns the room back into a counter with extra steps.
## So the goddess notices [i]Oren[/i], the blacksmith notices [i]the sword
## he made[/i], and nobody tallies.
##
## The one thing a line may count is the story's own premise -- four went
## down, and that number never changes, so saying it reports nothing about
## the player's progress. `test_dialogue.gd` section A asserts the harder
## half mechanically: [b]no line of dialogue anywhere contains a digit[/b],
## which is the same scan `test_shrine.gd` section E runs over the hall's
## labels.
##
## [b]The four names are [proposal] and they are the author's to
## overwrite.[/b] The design document names nobody -- §6 says only "a
## named predecessor", and §7.4's floor table names themes, not people.
## Four blanks read worse than four placeholders, so there are placeholders
## here, in one array, flagged. Changing them is editing this constant and
## nothing else.

## Four predecessors, in floor order: Flooded Dungeon, Lava, Ruined
## Churches, Temple. **[proposal] -- invented here, not in the GDD.**
const PREDECESSOR_NAMES: Array[String] = ["OREN", "VASHTI", "CALDER", "ISOLDE"]

## The three who are in the hall from the first minute. §7.1, [decided].
const RESIDENT_NAMES := {
	"goddess": "THE GODDESS",
	"blacksmith": "THE BLACKSMITH",
	"merchant": "THE MERCHANT",
}

## Speaker ids, in the order the hall stands them left to right.
const SPEAKER_IDS: Array[String] = [
	"blacksmith", "merchant", "goddess", "pred0", "pred1", "pred2", "pred3",
]


## The name over the box. Empty for an id nobody wrote lines for, which is
## how a typo in a scene's `speaker_id` shows up as blank rather than as a
## crash four frames later.
static func display_name(id: String) -> String:
	if RESIDENT_NAMES.has(id):
		return RESIDENT_NAMES[id]
	var index := predecessor_index(id)
	if index >= 0 and index < PREDECESSOR_NAMES.size():
		return PREDECESSOR_NAMES[index]
	return ""


## "pred2" -> 2. Anything else -> -1. The hall uses this to decide which
## reserved place a talker belongs to, so the mapping lives next to the
## names instead of being spelled out again in `shrine.gd`.
static func predecessor_index(id: String) -> int:
	if not id.begins_with("pred"):
		return -1
	var tail := id.substr(4)
	if not tail.is_valid_int():
		return -1
	return tail.to_int()


## True when every one of the four is standing in the hall. Membership,
## not a tally -- see the header.
static func all_home(rescued: Array[int]) -> bool:
	for i in PREDECESSOR_NAMES.size():
		if i not in rescued:
			return false
	return true


## What this speaker says, given who is home. Never empty for a known id:
## a speaker with nothing to say is a speaker the player walks up to and
## gets silence from, which reads as a bug.
static func lines_for(id: String, rescued: Array[int]) -> PackedStringArray:
	match id:
		"goddess":
			return _goddess(rescued)
		"blacksmith":
			return _blacksmith(rescued)
		"merchant":
			return _merchant(rescued)
	var index := predecessor_index(id)
	if index >= 0 and index < PREDECESSOR_NAMES.size():
		return _predecessor(index)
	return PackedStringArray()


## She is the reason the player respawns at all -- §7.5, [decided]: "The
## goddess's protection is the in-fiction reason the player respawns."
## She is also the one character who would obviously say the number, which
## is why she is the one this file is careful about.
static func _goddess(rescued: Array[int]) -> PackedStringArray:
	if all_home(rescued):
		return PackedStringArray([
			"The hall is full.",
			"There is nothing left below you but the thing that emptied it.",
			"Go down one more time. I will not need to bring you back.",
		])
	if 0 in rescued:
		return PackedStringArray([
			"Oren is standing behind you. He does not remember the water.",
			"That is one door that will not have to be held again.",
			"The others are still holding doors of their own. Go down.",
		])
	return PackedStringArray([
		"You are the fifth to walk in here.",
		"Four went down before you. The dark kept all of them.",
		"I cannot follow you down. I can only bring you back up.",
	])


## §7.1 says the Shrine's residents each have "a small service plus
## dialogue". The services are not built -- `CHANGE-BRIEF.md` §9.0.10 says
## so plainly, and `Run.gold` has had nothing to buy since §9.0.9. So the
## blacksmith says it himself, in fiction. An empty shop the game explains
## is a cold forge; an empty shop the game ignores is a missing feature.
static func _blacksmith(rescued: Array[int]) -> PackedStringArray:
	# He made the first one's sword, so he notices the first one by name.
	# Keyed on membership, not on the roster's size: if somebody else is
	# home and Oren is not, the sword line would be a lie.
	if 0 in rescued:
		return PackedStringArray([
			"He came back up carrying a sword I made.",
			"I have started cleaning the anvil. That is all, so far.",
			"Come back when there is more of us than there is of the dark.",
		])
	if not rescued.is_empty():
		return PackedStringArray([
			"Somebody walked back in here on their own feet. That is new.",
			"The anvil is still cold. Give me a reason and I will light it.",
		])
	return PackedStringArray([
		"My forge went cold the night the last of them went down.",
		"There is nothing on the rack and I will not pretend otherwise.",
		"Bring one of them home and I will find out what my hands still know.",
	])


## The same honesty on the other side of the hall. §7.2, [decided]: gold
## "is only earned in the dungeon and only spent in the Shrine."
static func _merchant(rescued: Array[int]) -> PackedStringArray:
	if not rescued.is_empty():
		return PackedStringArray([
			"One more face in the hall. I counted the shelves twice today.",
			"Still nothing on them. But a hall with people in it is worth stocking.",
		])
	return PackedStringArray([
		"You have been picking gold up down there. I can tell.",
		"There is nothing here to spend it on. My shelves are bare.",
		"Hold onto it. It does not weigh anything.",
	])


## A purified predecessor. §1 of the document: "Defeating one purifies it
## -- the monster becomes the person again." §9: "The game does not play a
## victory fanfare over a person waking up." Neither does the person.
##
## Each of the four remembers their own floor's hazard and nothing else,
## because that is the last thing that was true for them. **[proposal] --
## the hazards are §7.4's, the words are not the author's.**
static func _predecessor(index: int) -> PackedStringArray:
	match index:
		0:
			return PackedStringArray([
				"I was holding a door.",
				"I do not remember what was on the other side of it.",
				"You hit me very hard. Thank you.",
			])
		1:
			return PackedStringArray([
				"The floor was always moving down there.",
				"I stopped trusting it a long time before I stopped standing on it.",
			])
		2:
			return PackedStringArray([
				"I kept to the high windows. It felt safer up there.",
				"You cannot see what is standing under a high window.",
			])
		3:
			return PackedStringArray([
				"It was bright in there. Clean.",
				"I thought that meant somebody was still looking after it.",
			])
	return PackedStringArray()
