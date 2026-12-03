extends SceneTree
const Main = preload("res://main.gd")
const World = preload("res://world.gd")
const Bridge = preload("res://story/chapter1_bridge.gd")
const Clues = preload("res://story/chapter1_investigation.gd")
const Paths = preload("res://tests/fixtures/test_paths.gd")
var failures := 0
func check(ok: bool,label: String) -> void:
	if ok: print("PASS: ",label)
	else:
		failures += 1
		push_error(label)
func _initialize() -> void:
	for id in ["kael_token","device_log","device_key"]:
		var game := Main.new()
		game.mode = "single"
		game.world = World.fresh()
		World.born(game.world,"a","A")
		World.born(game.world,"b","B")
		var p: Dictionary = game.world.people.a
		p.x = Clues.EVIDENCE[id].x
		p.y = Clues.EVIDENCE[id].y
		var other: Dictionary = game.world.people.b.duplicate(true)
		var legacy: Dictionary = game.world.duplicate(true)
		var message := Bridge.inspect(legacy,"a",id)
		var result: Dictionary = game.inspect_chapter1("a",id)
		check(not result.recorded and result.message==message and game.world==legacy,id+" wolf parity")
		game.world.wolf.hp = 0
		legacy = game.world.duplicate(true)
		message = Bridge.inspect(legacy,"a",id)
		result = game.inspect_chapter1("a",id)
		check(result.recorded and result.message==message and game.world==legacy,id+" exact success parity")
		check(p.story.evidence[id].source==Clues.EVIDENCE[id].source and p.story.evidence[id].discovered_at==game.world.time,id+" provenance retained")
		check(p.story.evidence[id].fact==Clues.EVIDENCE[id].fact and p.story.evidence[id].inference==Clues.EVIDENCE[id].inference,id+" fact inference retained")
		check(game.world.people.b==other,id+" other player isolated")
		var before: Dictionary = game.world.duplicate(true)
		check(not game.inspect_chapter1("a",id).recorded and game.world==before,id+" duplicate no-op")
		var owner: String = game.inspection_targets[id].owner
		game.inspection_runtime.disable_module(owner)
		check(not game.inspect_chapter1("a",id).recorded and game.world==before,id+" disabled preserves state")
		check(Bridge.notebook(game.world,"a").contains(Clues.EVIDENCE[id].title),id+" notebook retained")
		game.inspection_runtime.enable_module(owner)
		check(not game.inspect_chapter1("a",id).recorded,id+" reactivation deduplicates")
		var path := Paths.path(id+".json")
		check(World.save_world(game.world,path),id+" v23 save")
		var loaded := World.load_world(path,false)
		check(loaded.version==23 and loaded.people.a.story.evidence.has(id),id+" v23 restore")
		game.free()
		for suffix in ["",".bak",".tmp"]:
			if FileAccess.file_exists(path+suffix): DirAccess.remove_absolute(path+suffix)
	quit(1 if failures else 0)
