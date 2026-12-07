extends SceneTree
var output := ""
func _initialize() -> void: call_deferred("run")
func capture(game, name: String) -> void:
	game.open_chapter1_notebook()
	await process_frame
	game.panel_text.scroll_to_line(game.panel_text.get_line_count()-1)
	await process_frame
	await RenderingServer.frame_post_draw
	var picture := root.get_texture().get_image()
	if picture.is_empty() or picture.save_png(output.path_join(name+".png")) != OK: quit(1)
func run() -> void:
	output = OS.get_environment("VESTIGE_VISUAL_OUTPUT")
	if not output.begins_with("/tmp/vestige-"): quit(1); return
	DirAccess.make_dir_recursive_absolute(output)
	var game = preload("res://tests/fixtures/story_network_game.gd").new()
	root.add_child(game)
	game.set_physics_process(false)
	game.save_path = output.path_join("synthetic-world.json")
	game.start_single()
	await capture(game,"before")
	game.world.people[game.me].x = 16.0
	game.world.people[game.me].y = 7.0
	game.inspect_chapter1(game.me,"last_promise",game.world.people[game.me].life)
	await capture(game,"after")
	game.mode = "menu"
	game.queue_free()
	await process_frame
	quit(0)
