extends SceneTree
## Explicit isolated QA launcher; synthetic content is opt-in and never production assembly.
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var directory := ""
	var synthetic := false
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--qa-dir="): directory = arg.trim_prefix("--qa-dir=")
		elif arg == "--synthetic": synthetic = true
		else: quit(1); return
	var pattern := RegEx.new()
	pattern.compile("^/tmp/vestige-manual-[A-Za-z0-9_-]+$")
	if pattern.search(directory) == null: quit(1); return
	if DirAccess.make_dir_recursive_absolute(directory) != OK: quit(1); return
	var game = preload("res://tests/fixtures/story_network_game.gd").new() if synthetic else preload("res://main.gd").new()
	root.add_child(game)
	game.save_path = directory.path_join("world.json")
	game.start_single()
	if game.mode != "single": quit(1); return
	DisplayServer.window_set_title("Vestige P7 QA · 합성 이야기" if synthetic else "Vestige P7 QA · 일반 콘텐츠")
	print("P7_MANUAL_QA_READY synthetic=",synthetic," save=",game.save_path)
