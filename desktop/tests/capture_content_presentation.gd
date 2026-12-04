extends SceneTree
## Actual renderer capture on a synthetic world; not human play QA.
const Main = preload("res://main.gd")
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var output := OS.get_environment("VESTIGE_VISUAL_OUTPUT")
	if not output.begins_with("/tmp/vestige-"):
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(output)
	var game := Main.new()
	root.add_child(game)
	game.set_physics_process(false)
	game.save_path=output.path_join("world.json")
	game.start_single()
	var p: Dictionary = game.world.people[game.me]
	for item in [{"name":"overview","x":9.0,"y":9.0},{"name":"sera","x":12.7,"y":4.5},{"name":"bran","x":7.7,"y":7.5},{"name":"kael","x":17.7,"y":14.0},{"name":"irene-house","x":16.7,"y":7.0}]:
		p.x=item.x
		p.y=item.y
		game.refresh()
		await process_frame
		await RenderingServer.frame_post_draw
		var screenshot := root.get_texture().get_image()
		if screenshot.is_empty() or screenshot.save_png(output.path_join(item.name+".png"))!=OK:
			quit(1)
			return
		print("CAPTURE ",item.name)
	game.mode="menu"
	game.queue_free()
	await process_frame
	quit(0)
