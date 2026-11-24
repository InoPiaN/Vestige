extends SceneTree
var game: Node
var vp: SubViewport
var output := "/tmp/vestige-save-ui"
func _initialize() -> void: call_deferred("run")
func shot(name: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png(output + "/" + name + ".png")
func run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--output="): output = arg.trim_prefix("--output=")
	DirAccess.make_dir_recursive_absolute(output)
	vp = SubViewport.new()
	vp.size = Vector2i(1280,800)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	game = preload("res://main.gd").new()
	vp.add_child(game)
	game.set_physics_process(false)
	game.mode = "single"
	game.save_path = preload("res://tests/fixtures/test_paths.gd").path("render.json")
	game.world = preload("res://world.gd").fresh()
	preload("res://world.gd").born(game.world,"local","저장 시험")
	game.world.people.local.offline = false
	game.menu.hide()
	game.ui.show()
	game.refresh()
	DirAccess.make_dir_absolute(game.save_path + ".tmp")
	game.checkpoint_current()
	await shot("pending")
	DirAccess.remove_absolute(game.save_path + ".tmp")
	game.retry_save_button.pressed.emit()
	await shot("recovered")
	var ok: bool = not game.checkpoints.pending(game.save_path) and not game.retry_save_button.visible
	print("SAVE_UI_RENDER: ", "PASS" if ok else "FAIL")
	game.free()
	quit(0 if ok else 1)
