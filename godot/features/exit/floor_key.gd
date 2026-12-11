class_name FloorKey
extends Pickup

## The thing the boss was carrying. It is thrown, it lands, it waits.
##
## [b]Everything it does is in `pickup.gd` now[/b], and this file is what
## is left when the only thing that makes a key a key is removed: nothing.
## That is the correct size for it. Run 11 needed the same arc for a
## chest's contents, and the design document's §4 already said the key and
## the chest's loot are the same kind of object -- things that eject and
## are "physical objects the player walks over".
##
## [b]Why it still exists as a type.[/b] `run.gd`, `key_drop.gd` and
## `test_floor_exit.gd` all ask `is FloorKey`, and the design document says
## there are four keys, "one per boss, visually distinct per floor". A
## floor's door has to be able to tell a key from a coin, and asking the
## type is how. The scene behind it -- `floor_key.tscn` -- is where the
## difference actually lives: a 14 x 12 shape and this floor's brass-and-
## teal sprite.
##
## [b]Why it is thrown and not placed.[/b] The design document decides this
## twice. §4: chest "contents eject automatically on open -- the player
## never opens a menu to take them." §7.2: "Chests open on interact and
## spit their contents out as physical objects the player walks over. No
## inventory screen interrupts a run." A key that simply appears under the
## body is the menu, drawn differently: the player still has to be told
## they got it. A key that is thrown is something they SAW leave him.
