extends SceneTree
## Capture driver for §7.4's four floors and §8's light rule.
##
##   godot --path godot --script res://tests/capture_floors.gd --quit-after 1200
##
## §8, [proposal] and the rule that holds the four floors together:
##
## > "01 cold from above -> 02 orange from below -> 03 coloured and raking
## > -> 04 gold from the front ... so the player always knows how deep they
## > are without reading the UI."
##
## That claim is about four pictures side by side, and it is the one claim
## in this project that a headless suite can never check: `test_floors.gd`
## asserts that each floor took its own light direction, which is not the
## same as asserting that a player can tell them apart. These four frames
## are what the author looks at to decide whether the rule works.
##
## Same room, same camera height, same player, same x -- so that what
## differs between the frames is only what the floor is.
##
## [b]It must run windowed.[/b] A dummy renderer draws nothing.

const MAIN := "res://game/main.tscn"
const SPECS: Array[String] = [
	"res://features/floor/floor_01.tres",
	"res://features/floor/floor_02.tres",
	"res://features/floor/floor_03.tres",
	"res://features/floor/floor_04.tres",
]
const OUT_DIR := "res://../out"
## Where the camera stands on each floor. **One number per floor, not one
## for all four**: a shot framed on floor one's ledge field shows floor
## three's climb as two slabs leaving the left edge, which is a picture of
## the wrong thing. Each is the middle of that floor's own ledges.
const VANTAGE: Array[float] = [860.0, 540.0, 480.0, 860.0]


func _init() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("capture_floors.gd needs a window; a dummy renderer "
			+ "would save four black rectangles and call them a study")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path(OUT_DIR))
	for i in SPECS.size():
		await _shot(i)
	quit(0)


func _shot(index: int) -> void:
	var room: Node = load(MAIN).instantiate()
	root.add_child(room)
	for _i in 10:
		await process_frame

	var spec: FloorSpec = load(SPECS[index])
	var build: FloorBuild = room.get_node(^"FloorBuild")
	build.apply(spec)

	# The camera follows the player, so the player is how the camera is
	# aimed. Held for a few frames because the follow is smoothed.
	var player: Node2D = room.get_node(^"Player")
	for _i in 24:
		player.global_position = Vector2(VANTAGE[index], 150.0)
		await process_frame

	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var name := "floor-%02d.png" % (index + 1)
	image.save_png(OUT_DIR + "/" + name)
	print("wrote %-16s %d x %d   %-16s %-18s light=%d  ledges=%d  traps=%d  boss hp=%d"
		% [name, image.get_width(), image.get_height(), spec.title,
		spec.theme, spec.light_from, spec.ledges.size(), spec.traps.size(),
		spec.guard_health])
	room.queue_free()
	await process_frame
