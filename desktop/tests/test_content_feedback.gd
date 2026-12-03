extends SceneTree
const Main = preload("res://main.gd")
const World = preload("res://world.gd")
var failures := 0
func check(ok: bool,label: String) -> void:
	if ok: print("PASS: ",label)
	else:
		failures += 1
		push_error(label)
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var game := Main.new()
	game.mode = "single"
	game.world = World.fresh()
	World.born(game.world,"a","A")
	game.ensure_inspection_content()
	var p: Dictionary = game.world.people.a
	var router = game.InspectionTargets
	var args := game.inspection_targets
	var adapters := game.inspection_adapters
	check(router.execute(args,adapters,game.world,"a",p.life,"unknown").status=="unregistered","unregistered status")
	check(router.execute(args,adapters,game.world,"a","old","last_promise").status=="life_mismatch","life mismatch status")
	check(router.execute(args,adapters,game.world,"a",p.life,"last_promise").status=="distance","distance status")
	p.room = "harbor"
	check(router.execute(args,adapters,game.world,"a",p.life,"last_promise").status=="region","region status")
	p.room = "village"
	p.x = 27.0
	p.y = 12.0
	check(game.inspect_chapter1("a","chapel_traces").status=="prerequisite","wolf prerequisite status")
	game.inspection_runtime.disable_module("chapter1.chapel")
	var response: Dictionary = game.inspect_chapter1("a","chapel_traces")
	check(response.status=="inactive" and not response.message.contains("chapel") and not response.message.contains("E05"),"inactive generic message has no internal IDs")
	game.inspection_runtime.enable_module("chapter1.chapel")
	game.world.wolf.hp = 0
	check(game.inspect_chapter1("a","chapel_traces").status=="recorded","success status")
	check(game.inspect_chapter1("a","chapel_traces").status=="duplicate","duplicate status")
	game.free()
	game = Main.new()
	root.add_child(game)
	game.set_physics_process(false)
	game.mode = "single"
	game.me = "a"
	game.world = World.fresh()
	World.born(game.world,"a","A")
	game.world.people.a.x = 5.0
	game.world.people.a.y = 8.0
	game.ensure_inspection_content()
	game.inspection_targets.last_promise.x = 5.0
	game.inspection_targets.last_promise.y = 8.0
	game.inspection_runtime.disable_module("chapter1.diary")
	game.interact()
	check(game.forge.visible and not game.world.people.a.has("story"),"disabled overlapping content does not block normal forge")
	game.free()
	quit(1 if failures else 0)
