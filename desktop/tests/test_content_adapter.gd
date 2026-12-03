extends SceneTree
const World = preload("res://world.gd")
const Bridge = preload("res://story/chapter1_bridge.gd")
const Diary = preload("res://story/chapter1_diary_content.gd")
const Binding = preload("res://content/content_binding.gd")
const Synthetic = preload("res://tests/fixtures/synthetic_interaction_content.gd")
const Main = preload("res://main.gd")
const Paths = preload("res://tests/fixtures/test_paths.gd")
var failures := 0
func check(ok: bool, label: String) -> void:
	if ok: print("PASS: ", label)
	else:
		failures += 1
		push_error(label)
func fresh() -> Dictionary:
	var w := World.fresh()
	World.born(w,"a","First")
	World.born(w,"b","Other")
	w.people.a.offline = false
	w.people.a.x = 16.0
	w.people.a.y = 7.0
	return w
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var w := fresh()
	var life: String = w.people.a.life
	var adapter = Diary.new()
	var before := w.duplicate(true)
	check(not adapter.interact(w,"a",life,Diary.TARGET).recorded and w == before, "unregistered content denied")
	check(not adapter.on_enable(), "unbound adapter cannot enable")
	var bound: Dictionary = Binding.build([Diary.definition()], {Diary.ID:adapter}, "single")
	check(bound.accepted, "production diary binding validated")
	var runtime = bound.runtime
	check(not adapter.interact(w,"a",life,Diary.TARGET).recorded and w == before, "registered inactive content denied")
	check(runtime.enable_module(Diary.ID) and runtime.enable_module(Diary.ID), "idempotent enable")
	check(not adapter.interact(w,"a","stale",Diary.TARGET).recorded and w == before, "stale life request denied")
	check(not adapter.interact(w,"b",life,Diary.TARGET).recorded and w == before, "other owner life denied")
	check(not adapter.interact(w,"missing",life,Diary.TARGET).recorded and w == before, "missing owner denied")
	check(not adapter.interact(w,"a",life,"chapel_traces").recorded and w == before, "unbound target denied")
	var legacy := w.duplicate(true)
	var message := Bridge.inspect(legacy,"a",Diary.TARGET)
	var result: Dictionary = adapter.interact(w,"a",life,Diary.TARGET)
	check(result.recorded and result.message == message and w == legacy, "existing E01 rules and event state exact parity")
	var record: Dictionary = adapter.read_state(w,"a",life)
	check(record.source == "이렌의 집 · 입구 책장" and record.discovered_at == w.time and record.has("fact") and record.has("inference"), "source time and fact inference preserved")
	check(w.people.b == before.people.b, "other person unchanged")
	check(adapter.read_state(w,"a","old").is_empty() and adapter.read_state(w,"b",life).is_empty(), "read boundary rejects other life")
	record.fact = "tampered"
	check(adapter.read_state(w,"a",life).fact != "tampered", "read returns detached evidence")
	before = w.duplicate(true)
	check(not adapter.interact(w,"a",life,Diary.TARGET).recorded and w == before, "repeat request adds no evidence or event")
	check(runtime.disable_module(Diary.ID) and not adapter.interact(w,"a",life,Diary.TARGET).recorded and w == before, "disable blocks requests preserves evidence")
	check(adapter.read_state(w,"a",life).is_empty(), "disabled adapter state access denied")
	check(Bridge.notebook(w,"a").contains("마지막 약속 일기"), "existing notebook keeps disabled content record")
	check(runtime.enable_module(Diary.ID) and adapter.read_state(w,"a",life).id == Diary.TARGET, "reactivation reads original evidence")
	check(not Binding.build([Diary.definition()], {Diary.ID:adapter}, "single").accepted, "same adapter cannot bind twice")
	var client = Diary.new()
	var client_bound: Dictionary = Binding.build([Diary.definition()], {Diary.ID:client}, "client")
	client_bound.runtime.enable_module(Diary.ID)
	check(not client.interact(w,"a",life,Diary.TARGET).recorded, "client mutation blocked by bound authority")
	client_bound.runtime.shutdown()
	client_bound.runtime.free()
	for scenario in ["dead", "offline", "region", "distance"]:
		var invalid := fresh()
		match scenario:
			"dead": invalid.people.a.alive = false
			"offline": invalid.people.a.offline = true
			"region": invalid.people.a.room = "harbor"
			"distance": invalid.people.a.x = 1.0
		check(not adapter.interact(invalid,"a",invalid.people.a.life,Diary.TARGET).recorded, "existing guard " + scenario)
	var path := Paths.path("p2-world.json")
	check(World.save_world(w,path), "v23 save unchanged")
	var loaded := World.load_world(path,false)
	var restart = Diary.new()
	var restarted: Dictionary = Binding.build([Diary.definition()], {Diary.ID:restart}, "server")
	restarted.runtime.enable_module(Diary.ID)
	var restored_record: Dictionary = restart.read_state(loaded,"a",life)
	var original_record: Dictionary = adapter.read_state(w,"a",life)
	check(loaded.version == 23 and restored_record.id == original_record.id and restored_record.fact == original_record.fact and restored_record.inference == original_record.inference and restored_record.source == original_record.source and float(restored_record.discovered_at) == float(original_record.discovered_at) and int(restored_record.order) == int(original_record.order), "new runtime restores through existing world store")
	loaded.people.a.offline = false
	check(not restart.interact(loaded,"a",life,Diary.TARGET).recorded, "restart dedup uses existing evidence")
	World.die(loaded,"a","fixture death")
	World.born(loaded,"a","Successor")
	loaded.people.a.offline = false
	loaded.people.a.x = 16.0
	loaded.people.a.y = 7.0
	check(restart.read_state(loaded,"a",loaded.people.a.life).is_empty(), "successor does not inherit evidence")
	check(not restart.interact(loaded,"a",life,Diary.TARGET).recorded, "old life rejected after rebirth")
	check(restart.interact(loaded,"a",loaded.people.a.life,Diary.TARGET).recorded, "new life can independently discover")
	restarted.runtime.shutdown()
	restarted.runtime.free()
	var synth = Synthetic.new()
	var combined: Dictionary = Binding.build([Synthetic.definition(),Diary.definition()], {Diary.ID:Diary.new(),"test.interaction":synth},"single",true)
	check(combined.accepted and combined.order == [Diary.ID,"test.interaction"], "synthetic content binds using same contract without Core edits")
	combined.runtime.enable_module("test.interaction")
	check(synth.interact(w,"a",life,"fixture").recorded and not synth.interact(w,"a",life,"fixture").recorded, "synthetic request and domain dedup")
	combined.runtime.disable_module("test.interaction")
	check(not synth.interact(w,"a",life,"fixture").recorded, "synthetic disabled through same runtime")
	combined.runtime.enable_module("test.interaction")
	check(synth.read_state(w,"a",life).seen, "synthetic reactivation retains external state")
	combined.runtime.shutdown()
	combined.runtime.free()
	check(not Binding.build([Synthetic.definition()], {"test.interaction":Synthetic.new()}, "single").accepted, "production rejects synthetic binding")
	var wrong := Diary.definition()
	wrong.state_schema_version = 2
	check(not Binding.build([wrong], {Diary.ID:Diary.new()}, "single").accepted, "schema adapter mismatch rejected")
	wrong = Diary.definition()
	wrong.adapter = "other.adapter"
	check(not Binding.build([wrong], {Diary.ID:Diary.new()}, "single").accepted, "adapter key mismatch rejected")
	var good = Diary.new()
	var bad = Synthetic.new()
	bad.invalid_state = true
	var failed: Dictionary = Binding.build([Diary.definition(),Synthetic.definition()],{Diary.ID:good,"test.interaction":bad},"single",true)
	check(not failed.accepted and not good.available() and not good._bound, "failed runtime batch leaves no binding or activation")
	runtime.shutdown()
	check(not adapter.interact(w,"a",life,Diary.TARGET).recorded, "shutdown blocks retained adapter reference")
	runtime.free()
	# Existing E and N composition; only temporary world paths.
	var game := Main.new()
	root.add_child(game)
	game.set_physics_process(false)
	game.save_path = Paths.path("p2-input.json")
	game.start_single()
	var person: Dictionary = game.world.people[game.me]
	person.x = 16.0
	person.y = 7.0
	game.ensure_inspection_content()
	var child_count := game.get_child_count()
	game.inspection_runtime.disable_module(Diary.ID)
	game.chapter1_interaction_adapter_enabled = false
	game.interact()
	check(not person.get("story",{}).get("evidence",{}).has(Diary.TARGET), "E path cannot bypass disabled module via legacy flag")
	game.inspection_runtime.enable_module(Diary.ID)
	game.interact()
	check(person.story.evidence.has(Diary.TARGET), "E path reaches registered diary")
	var event_count: int = person.events.size()
	game.ensure_inspection_content()
	game.interact()
	check(game.get_child_count() == child_count and person.events.size() == event_count, "repeated input setup has no duplicate runtime or event")
	game.open_chapter1_notebook()
	check(game.panel.visible and game.panel_text.text.contains("마지막 약속 일기"), "N notebook displays registered evidence")
	game.mode = "menu"
	game.free()
	for file in [path, path+".bak", path+".tmp", Paths.path("p2-input.json"),Paths.path("p2-input.json.bak")]:
		if FileAccess.file_exists(file): DirAccess.remove_absolute(file)
	quit(1 if failures else 0)
