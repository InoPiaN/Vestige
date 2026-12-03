extends SceneTree
const Main = preload("res://main.gd")
const World = preload("res://world.gd")
const Bridge = preload("res://story/chapter1_bridge.gd")
const Targets = preload("res://content/inspection_targets.gd")
const Paths = preload("res://tests/fixtures/test_paths.gd")
var failures := 0
func check(ok: bool,label: String) -> void:
	if ok: print("PASS: ",label)
	else:
		failures += 1
		push_error(label)
func fresh() -> Dictionary:
	var w := World.fresh()
	World.born(w,"a","A")
	World.born(w,"b","B")
	w.people.a.x = 27.0
	w.people.a.y = 12.0
	return w
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var game := Main.new()
	game.mode = "single"
	game.world = fresh()
	check(game.ensure_inspection_content() and game.inspection_targets.size()>=2,"E01 E05 share assembly without main changes")
	var legacy: Dictionary = game.world.duplicate(true)
	var response: String = Bridge.inspect(legacy,"a","chapel_traces")
	var result: Dictionary = game.inspect_chapter1("a","chapel_traces")
	check(not result.recorded and result.message==response and game.world==legacy,"wolf prerequisite preserves legacy response and state")
	check(not Targets.candidate(game.inspection_targets,game.inspection_adapters,game.world,"a").can_collect,"wolf blocks preview availability")
	game.world.wolf.hp = 0
	legacy = game.world.duplicate(true)
	response = Bridge.inspect(legacy,"a","chapel_traces")
	result = game.inspect_chapter1("a","chapel_traces")
	check(result.recorded and result.message==response and game.world==legacy,"E05 success exactly matches legacy")
	check(game.world.people.a.story.chapter1.evidence_links.has("E05"),"existing logical E05 unchanged")
	check(not game.world.people.b.has("story"),"second person state isolated")
	var before: Dictionary = game.world.duplicate(true)
	check(not game.inspect_chapter1("a","chapel_traces").recorded and game.world==before,"E05 repeat no record event duplication")
	game.inspection_runtime.disable_module("chapter1.chapel")
	check(not game.inspect_chapter1("a","chapel_traces").recorded and game.world==before,"disabled E05 preserved and blocked")
	game.world.people.a.x = 16.0
	game.world.people.a.y = 7.0
	check(game.inspect_chapter1("a","last_promise").recorded,"E01 active independently of disabled E05")
	check(Bridge.notebook(game.world,"a").contains("예배당 현장 흔적") and Bridge.notebook(game.world,"a").contains("마지막 약속 일기"),"notebook preserves both contents")
	game.inspection_runtime.enable_module("chapter1.chapel")
	game.world.people.a.x = 27.0
	game.world.people.a.y = 12.0
	check(not game.inspect_chapter1("a","chapel_traces").recorded and game.world.people.a.story.evidence.size()==2,"reactivation does not duplicate E05")
	var path := Paths.path("p3-chapel.json")
	check(World.save_world(game.world,path),"both contents save in unchanged v23")
	var loaded := World.load_world(path,false)
	check(loaded.version==23 and loaded.people.a.story.evidence.size()==2,"both contents restore in v23")
	game.free()
	# Real E/N and nearby ordinary forge interaction through existing main UI.
	game = Main.new()
	root.add_child(game)
	game.set_physics_process(false)
	game.save_path = Paths.path("p3-input.json")
	game.start_single()
	var person: Dictionary = game.world.people[game.me]
	person.x = 27.0
	person.y = 12.0
	game.world.wolf.hp = 0
	game.interact()
	check(person.get("story",{}).get("evidence",{}).has("chapel_traces"),"E input reaches registered E05")
	game.open_chapter1_notebook()
	check(game.panel_text.text.contains("예배당 현장 흔적"),"N input shows E05")
	game.panel.hide()
	for place in World.PLACES:
		if place.kind == "forge":
			person.x = place.x
			person.y = place.y + 1.0
	game.interact()
	check(game.forge.visible,"ordinary forge interaction retained")
	game.mode = "menu"
	game.free()
	for base in [path,Paths.path("p3-input.json")]:
		for suffix in ["",".bak",".tmp"]:
			if FileAccess.file_exists(base+suffix): DirAccess.remove_absolute(base+suffix)
	quit(1 if failures else 0)
