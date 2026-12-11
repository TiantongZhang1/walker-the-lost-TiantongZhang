class_name Loot
extends Pickup

## What a chest spits out. A [Pickup] that knows what it is worth and
## nothing about who wants it.
##
## [b]It applies no effect.[/b] It emits [signal Pickup.taken] and stops.
## `chest.gd` is the broker that turns that into gold or into health, the
## same shape `key_drop.gd` uses between [FloorKey] and [Run]. The reason
## is the one the design document gives for keys -- the same bodies are
## "reskinned and re-tuned across floors", and a coin that writes to `Run`
## is this game's coin rather than a coin.
##
## [b]Why `kind` is an enum and not four subclasses.[/b] The difference
## between a coin and a flask is one branch in the broker and one sprite in
## a scene. §4 of the design document lists three pickups -- gold, health
## flask, MP flask -- and two of them differ only in which number they add
## to. A class per number is a class per number.

## §4's pickup list. `MP_FLASK` is deliberately absent: this game has no
## MP, and an enum value nothing can produce is a promise in the wrong
## file. It goes in when a spell does.
enum Kind { GOLD, FLASK }

## Set in the scene, not by whoever spawns this -- a coin scene is a coin.
@export var kind: Kind = Kind.GOLD
## Gold when [member kind] is `GOLD`, health points when it is `FLASK`.
## The chest overwrites this when it ejects, because how much a floor's
## chest is worth is the floor's decision and not the coin's.
@export var amount: int = 1
