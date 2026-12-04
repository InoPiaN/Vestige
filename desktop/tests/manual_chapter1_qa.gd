extends SceneTree
## Opt-in manual QA launcher. Never starts the production user:// save path.
const Main = preload("res://main.gd")
const Assembly = preload("res://story/chapter1_content_assembly.gd")
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var directory := ""
	var disabled: PackedStringArray = []
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--qa-dir="): directory = arg.trim_prefix("--qa-dir=")
		elif arg.begins_with("--disable="): disabled = arg.trim_prefix("--disable=").split(",",false)
		else:
			push_error("Unknown manual QA argument")
			quit(1)
			return
	var pattern := RegEx.new()
	pattern.compile("^/tmp/vestige-manual-[A-Za-z0-9_-]+$")
	if pattern.search(directory) == null:
		push_error("Use a newly created /tmp/vestige-manual-* directory")
		quit(1)
		return
	var known: Array = []
	for definition in Assembly.definitions(): known.append(definition.content_id)
	for id in disabled:
		if not id in known:
			push_error("Unknown QA module")
			quit(1)
			return
	if DirAccess.make_dir_recursive_absolute(directory) != OK:
		quit(1)
		return
	var game := Main.new()
	game.name = "Vestige"
	root.add_child(game)
	game.save_path = directory.path_join("world.json")
	game.start_single()
	if game.mode != "single" or not game.ensure_inspection_content():
		quit(1)
		return
	for id in disabled:
		if not game.inspection_runtime.disable_module(id):
			quit(1)
			return
	print("MANUAL_QA_READY save=",game.save_path," disabled=",disabled)
