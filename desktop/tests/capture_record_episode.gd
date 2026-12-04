extends SceneTree
const Main=preload("res://main.gd")
const Data=preload("res://story/record_episode_data.gd")
var output: String
func _initialize() -> void: call_deferred("run")
func capture(name: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var image:=root.get_texture().get_image()
	if image.is_empty() or image.save_png(output.path_join(name+".png"))!=OK: quit(1)
	print("CAPTURE ",name)
func run() -> void:
	output=OS.get_environment("VESTIGE_VISUAL_OUTPUT")
	if not output.begins_with("/tmp/vestige-"): quit(1);return
	DirAccess.make_dir_recursive_absolute(output)
	var game:=Main.new();root.add_child(game);game.set_physics_process(false)
	game.save_path=output.path_join("world.json");game.start_single()
	await capture("01-world")
	for step in [["accept","sera"],["enter","house"],["list","house"],["discover","house"],["report","sera"],["permit","sera"],["transfer","house"],["review","sera"],["observe","sera"]]:
		var at:=Data.point(step[1]);game.world.people[game.me].x=at.x;game.world.people[game.me].y=at.y;game.refresh()
		if step[0]!="observe":game.open_record_episode()
		game.choose_record_episode(step[0])
		if step[0] in ["accept","enter","observe"]: await capture(step[0])
	game.mode="menu";game.queue_free();await process_frame;quit(0)
