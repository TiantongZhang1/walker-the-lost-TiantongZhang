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
## [b]The first conversation is an introduction.[/b] With nobody rescued,
## a player is meeting these three for the first time and has read no
## design document: the goddess explains what the miasma did, who went
## down, and why hitting them is a rescue; the blacksmith explains that he
## armed all four of them, which is why his forge is cold; the merchant
## explains that gold is earned below and spent here. The game has no
## other place to say any of that -- §8 is [decided] that there is no
## floor number on screen and the UI stays out of the way.
##
## [b]After that, the script is keyed on HOW DEEP the rescues have got.[/b]
## §3's flow chart gates each descent on the key from the floor above, so
## the four are always rescued in floor order and the deepest index in the
## roster is also the most recent arrival. Each of the four therefore
## changes what all three residents say, once -- which is the author's
## instruction for this run, in their words: the dialogue changes when
## somebody new comes home from a different floor, and not before.
##
## [b]The one rule: a line may react to WHO is home. No line may report
## HOW MANY.[/b]
##
## §2 is [decided] twice over -- "two progress bars and only one of them
## is in the UI... the invisible one is how many people are standing in
## the room you come home to" -- and the obvious way to break it is not a
## label. It is the goddess helpfully saying "three of them are still down
## there". That turns the room back into a counter with extra steps. So
## she names Oren, the blacksmith names the sword he made, the merchant
## names what somebody asked him for, and nobody tallies.
##
## [b]Her last script is the ending.[/b] With all four home there is
## nothing under the hall, and reading the goddess's full-hall
## conversation to its end is what starts `ascension.gd` -- see
## `shrine.gd`'s `talk_to`. It is written here and not in that file for
## the reason every other line is: §2's rule is enforced by scanning this
## file, and a farewell written anywhere else is a farewell nothing scans.
##
## The one thing a line may count is the story's own premise -- four went
## down, and that number never changes, so saying it reports nothing about
## the player's progress. `test_dialogue.gd` section A asserts the harder
## half mechanically: [b]no line of dialogue anywhere contains a digit[/b],
## which is the same scan `test_shrine.gd` section E runs over the hall's
## labels.
##
## [b]The four names, their trades and every word they say are [proposal]
## and they are the author's to overwrite.[/b] The design document names
## nobody -- §6 says only "a named predecessor", and §7.4's floor table
## names themes, not people. The trades are read off §7.4's own hazards so
## that each predecessor belongs to the floor that took them: still water,
## moving ground, bad sightlines, a temple that looks safe.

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


## The deepest predecessor who is home, or -1 for an empty hall. This is
## the one number this file branches on, and it is a floor index rather
## than a head count: §3's descent gate means the four arrive in order, so
## "the deepest one home" and "the one who just got home" are the same
## person. The roster on disk is a sorted set with no arrival order in it,
## which is why the depth is the thing that can be asked.
static func newest_home(rescued: Array[int]) -> int:
	var deepest := -1
	for i in rescued:
		if i > deepest and i < PREDECESSOR_NAMES.size():
			deepest = i
	return deepest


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
	var deep := newest_home(rescued)
	match id:
		"goddess":
			return _goddess(deep)
		"blacksmith":
			return _blacksmith(deep)
		"merchant":
			return _merchant(deep)
	var index := predecessor_index(id)
	if index >= 0 and index < PREDECESSOR_NAMES.size():
		return _predecessor(index)
	return PackedStringArray()


## She is the reason the player respawns at all -- §7.5, [decided]: "The
## goddess's protection is the in-fiction reason the player respawns." So
## the empty-hall script is hers to carry: it is the only place the game
## explains the miasma, the four, and what a boss fight in this game is
## actually for.
##
## She is also the one character who would obviously say the number, which
## is why she is the one this file is careful about.
static func _goddess(deep: int) -> PackedStringArray:
	match deep:
		0:
			return PackedStringArray([
				"Oren is behind you. He has not said much since he came up, but he is standing, and he is himself.",
				"That is what is underneath every one of them. Hold onto it when the next one is swinging at you.",
				"The others are further down than he was. Go down, and keep going down.",
			])
		1:
			return PackedStringArray([
				"Vashti came up through the heat and did not speak for a day.",
				"She is talking to Oren now. I had not thought about what it would be like for the two of them to meet again.",
				"Below her the floors stop being rooms and start being drops. Mind your footing.",
			])
		2:
			return PackedStringArray([
				"Calder will not come near the altar fire. He says he has had enough of coloured light to last him.",
				"There is one floor under his, and it is the one all of this came out of.",
				"The temple is the only place down there that still looks like it was ever loved. Do not believe it.",
			])
		3:
			return PackedStringArray([
				"The hall is full. Isolde went down first and came back last, and she has not let go of Oren's sleeve since.",
				"Listen to them. Arguing about rope, in my shrine, after all of that.",
				"The mist has gone thin. Thin enough that I can reach up through it once, if I spend the rest of myself doing it.",
				"There is a morning up there. Not one of them has seen one since before you were born. Stand with them.",
				"I cannot come. I am the shrine, and somebody has to hold the stair shut behind you.",
				"Go on. Up.",
			])
	return PackedStringArray([
		"I am what is left of the god this shrine was built for. Not much. Enough to open my eyes when somebody walks in.",
		"Below us are four floors, and a miasma that came up through all of them. It does not kill. It is worse than that.",
		"It takes a person and leaves the shape of one, walking around, holding whatever they were holding.",
		"Four went down before you: a guard, a digger, a bellringer, a priest. Every one of them is still down there.",
		"I cannot follow you. All I can do is catch you when you die, and put you back on your feet in this room.",
		"So go down. Hit them until they remember who they are, and bring them home to me. That is the whole of it.",
	])


## [b]A10 run 20: two of his five scripts are an upgrade being handed
## over.[/b] The author asked for the sword to be reforged after floor one
## and again after floor three, and `WeaponRack.TIER_AFTER` is those two
## floors. The lines are HERE rather than in a hand-over table for the
## reason every other line is -- §2's rule is enforced by scanning this
## file -- and they describe a change that has ALREADY happened, which is
## §9.0.17's rule about the weapon swap applied to the thing the swap
## became: the player is holding the longer blade on the frame they walk
## into the hall, and he is telling them why.


## §7.1 says the Shrine's residents each have "a small service plus
## dialogue". The services are not built -- `CHANGE-BRIEF.md` §9.0.10 says
## so plainly, and `Run.gold` has had nothing to buy since §9.0.9. So the
## [b]A10 run 14c: what he says when he hands something over.[/b] Kept in
## this file and not in `shrine.gd` for the reason every other line is:
## §2's rule -- a line may react to WHO is home and never to how many --
## is enforced by scanning this file, and a line written anywhere else is
## a line nothing scans. `test_weapon.gd` section F scans these too.
##
## [b]The staff is his own and that contradicts nothing.[/b] His
## empty-hall script says "Isolde's staff ... still down there" and "there
## is nothing on the rack". The rack is stock. This is not stock, and the
## lines say so out loud rather than leaving a reader to reconcile them.
const WEAPON_LINES := {
	"sword": [
		"The sword back, then. Here.",
		"Short reach. It has never once failed to land.",
	],
	"staff": [
		"Then take this. It never went on the rack -- I made it for myself, the winter my hands first went bad.",
		"It throws a light as far as you can see. It will not parry anything.",
	],
}


## What the merchant says as he hands the reforged blade over, by TIER.
##
## [b]The transaction lives entirely in here and not in his script.[/b]
## `shrine.gd` appends these only when there is actually something to hand
## over, so a player standing in front of him on a second visit gets his
## ordinary lines and no dangling "give me your sword". That is the same
## division [constant WEAPON_LINES] has had since run 17, and it is what
## stops a script promising a thing the room has already done.
##
## **Nobody pays.** §7.2 is [decided] that gold "is only earned in the
## dungeon and only spent in the Shrine", and the spending half still does
## not exist -- so rather than invent a price that could strand a player
## who spent theirs, he says out loud why there is not one. §7.3's "small
## service plus dialogue, with the weight on the dialogue" is the rule
## this hall has run on since run 17 and it is unchanged.
##
## No line here holds a digit. §2, [decided], and `test_upgrade.gd` scans
## this dictionary for one.
const REFORGE_LINES := {
	1: [
		"Wait -- before you go down. Steel, out of the crates I never unpacked, and a smith who has just remembered what his hands are for.",
		"There. Drawn out a hand's width and re-tempered. Same sword, longer than it was.",
		"No, you are not paying me. It is stock I could never have sold to anybody.",
	],
	2: [
		"Wait. The bellringer's hook came up bent into a shape nobody put in it, and I have been staring at it all night.",
		"So has he. Give me the sword -- there. Swing it and see.",
		"It throws the cut now. Neither of us will tell you how, because neither of us knows.",
	],
}


## What he says while handing over the blade at [param tier]. Empty for a
## tier with nothing written for it, so a fourth blade costs a line rather
## than a crash.
static func reforge_lines(tier: int) -> PackedStringArray:
	var said: Variant = REFORGE_LINES.get(tier)
	if said == null:
		return PackedStringArray()
	return PackedStringArray(said as Array)


## What the blacksmith says as he hands over [param weapon_id]. Empty for
## an id this build does not have, so an unknown weapon costs a line
## rather than a crash.
static func weapon_lines(weapon_id: String) -> PackedStringArray:
	var said: Variant = WEAPON_LINES.get(weapon_id)
	if said == null:
		return PackedStringArray()
	return PackedStringArray(said as Array)


## blacksmith says it himself, in fiction. An empty shop the game explains
## is a cold forge; an empty shop the game ignores is a missing feature.
##
## [b]A10 run 21 gave these three scripts back their original words.[/b]
## Run 20 had him announcing the two sword upgrades; the author moved that
## service to the merchant, so the man who announces it moved with it. He
## still swaps the LINE -- see [constant WEAPON_LINES] -- and this is the
## only thing in his scripts that ever claimed otherwise.
static func _blacksmith(deep: int) -> PackedStringArray:
	match deep:
		0:
			return PackedStringArray([
				"He came back up carrying a sword I made.",
				"Twenty years old, that blade, and the water did not eat it.",
				"I have started cleaning the anvil. That is all, so far.",
			])
		1:
			return PackedStringArray([
				"Vashti brought her picks back. One of them.",
				"The other is somewhere in the basalt and I am welcome to go and fetch it myself, she says.",
				"The coals are lit. I am not selling yet. I am remembering how.",
			])
		2:
			return PackedStringArray([
				"Calder's hook came back bent into a shape I did not put in it. He will not say what bent it.",
				"Give me a little longer. I am closer to being a smith again than I have been in years.",
			])
		3:
			return PackedStringArray([
				"All four of them, and all four of my pieces, in one room. I have not had a day like this since before the mist.",
				"Whatever is under us -- I would like to have made the thing that goes down to meet it.",
			])
	return PackedStringArray([
		"You will be the fifth person I arm. I would rather you were the first I ever armed twice.",
		"Oren's sword, Vashti's picks, Calder's hook, Isolde's staff. All off this anvil, and all of them still down there.",
		"So the forge is cold, there is nothing on the rack, and I will not stand here and pretend otherwise.",
		"Bring one of them home and I will find out what my hands still know.",
	])


## The same honesty on the other side of the hall. §7.2, [decided]: gold
## "is only earned in the dungeon and only spent in the Shrine" -- and the
## spending half does not exist, so he is the one who has to say it.
static func _merchant(deep: int) -> PackedStringArray:
	match deep:
		0:
			return PackedStringArray([
				"The quiet one with the sword. He has not bought anything.",
				"But he looked at the shelves, which is more than anybody has done in a very long time.",
				"Keep bringing them up. Shelves follow people.",
			])
		1:
			return PackedStringArray([
				"Two of them against that wall, arguing about rope. Rope! I could get rope.",
				"I am thinking about stock again, and that is your doing, not mine.",
			])
		2:
			return PackedStringArray([
				"The bellringer asked me for a lamp today. Asked. Like a customer.",
				"I had to tell him no, and it was the best no I have given in years.",
				"One more.",
			])
		3:
			return PackedStringArray([
				"All of them, and you.",
				"I have a list now. It is long, and none of it is in my hands yet, but it is a list, and last week it was not.",
				"Come back up. There will be something on these shelves.",
			])
	return PackedStringArray([
		"A customer. I had begun to think the word had gone out of use.",
		"There is gold down there -- in the chests, on the floor, in the mud. Pick up every piece of it.",
		"You cannot spend it on the way down. Only here. That is not a rule I made, it is just how far my legs go.",
		"And my shelves are bare, so for now it is a weight that weighs nothing. Carry it anyway. Habits outlive shops.",
	])


## A purified predecessor. §1 of the document: "Defeating one purifies it
## -- the monster becomes the person again." §9: "The game does not play a
## victory fanfare over a person waking up." Neither does the person.
##
## Each of the four introduces themselves and remembers their own floor's
## hazard, because that is the last thing that was true for them. The
## hazards are §7.4's; **the trades and the words are [proposal].**
static func _predecessor(index: int) -> PackedStringArray:
	match index:
		0:
			return PackedStringArray([
				"Oren. I held the first door.",
				"I do not remember what was on the other side of it. I remember the water. Up to here. For years.",
				"You hit me very hard. Thank you.",
			])
		1:
			return PackedStringArray([
				"Vashti. I went down to find him and I got two floors.",
				"The ground moves down there. I stopped trusting it a long time before I stopped standing on it.",
				"Do not stand still. That is all the advice I have.",
			])
		2:
			return PackedStringArray([
				"Calder. I rang the bells here, back when there was a here.",
				"I kept to the high windows because it felt safer up there. You cannot see what is standing under a high window.",
				"Look down more than you want to.",
			])
		3:
			return PackedStringArray([
				"Isolde. I was the first one down.",
				"It was bright in there. Clean. I thought that meant somebody was still looking after the place.",
				"Somebody is. That is the problem.",
			])
	return PackedStringArray()
