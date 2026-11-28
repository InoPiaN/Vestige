extends SceneTree
const World = preload("res://world.gd")
const Store = preload("res://world_store.gd")
const Bundle = preload("res://persistence/world_module_bundle.gd")
const Runtime = preload("res://core/module_runtime.gd")
const Module = preload("res://tests/fixtures/observation_module.gd")
const Paths = preload("res://tests/fixtures/test_paths.gd")
var failures := 0
func check(ok: bool, label: String) -> void:
	if ok: print("PASS: ",label)
	else:
		failures += 1
		push_error(label)
func write(path: String, text: String) -> void:
	var file := FileAccess.open(path,FileAccess.WRITE)
	file.store_string(text);file.close()
func _initialize() -> void:
	var source := Paths.path("source.json")
	var destination := Paths.path("converted")
	var world := World.fresh()
	World.born(world,"a","Migration QA")
	world.people.a.offline = false
	world.people.a.x = 16.0
	world.people.a.y = 7.0
	preload("res://story/chapter1_bridge.gd").inspect(world,"a","last_promise")
	check(World.save_world(world,source),"synthetic v23 source created")
	var raw := FileAccess.get_file_as_string(source)
	var backup := FileAccess.get_file_as_string(source+".bak")
	var runtime := Runtime.new("server")
	runtime.register_module(Module.new())
	runtime.enable_module("test.observation")
	runtime.dispatch("test.observation",{"id":"one","type":"observation.record","payload":{"target":"object"}})
	check(Bundle.export_v23_copy(source,destination,runtime),"v23 and module snapshot exported into one new bundle")
	check(FileAccess.get_file_as_string(source)==raw and FileAccess.get_file_as_string(source+".bak")==backup,"source and backup bytes preserved")
	var target := destination.path_join("bundle.json")
	var output := FileAccess.get_file_as_string(target)
	check(not Bundle.export_v23_copy(source,destination,runtime) and FileAccess.get_file_as_string(target)==output,"existing destination never overwritten")
	var data := Store.read(target)
	check(data.world==Store.read(source) and data.modules.modules["test.observation"].processed_event_ids==["one"],"world and receipts share the same envelope")
	var restored := Runtime.new()
	restored.register_module(Module.new())
	var recovered := Bundle.restore_world(data,restored)
	check(recovered==data.world and restored.state_for("test.observation").observed==["object"],"both domains restored before activation")
	recovered.people.a.gold += 1
	check(recovered!=data.world,"returned world is detached from envelope")
	restored.enable_module("test.observation")
	check(not restored.dispatch("test.observation",{"id":"one","type":"observation.record","payload":{"target":"duplicate"}}),"migration retains duplicate protection")
	check(Bundle.restore_world(data,restored).is_empty(),"active runtime blocks restoration")
	restored.disable_module("test.observation")
	var before := restored.snapshot()
	var bad := data.duplicate(true)
	bad.world.people.a.erase("journal")
	check(Bundle.restore_world(bad,restored).is_empty() and restored.snapshot()==before,"invalid world cannot partially restore modules")
	bad=data.duplicate(true);bad.modules.modules["test.observation"].state_version=99
	check(Bundle.restore_world(bad,restored).is_empty() and restored.snapshot()==before,"future module version rejected atomically")
	bad=data.duplicate(true);bad.world.extra=Vector2.ZERO
	check(not Bundle.valid(bad,restored),"non JSON world values cannot be silently converted")
	bad=data.duplicate(true);bad.envelope_version=2
	check(not Bundle.valid(bad,restored),"future envelope rejected")
	bad=data.duplicate(true);bad.modules.modules.unknown=bad.modules.modules["test.observation"]
	check(not Bundle.valid(bad,restored),"unregistered module cannot be silently dropped")
	bad=data.duplicate(true);bad.modules.modules.erase("test.observation")
	check(not Bundle.valid(bad,restored),"missing registered module rejected")
	check(not Bundle.pack(world,restored).is_empty(),"disabled modules remain in exported state")
	var client := Runtime.new("client")
	client.register_module(Module.new())
	check(not Bundle.export_v23_copy(source,Paths.path("client"),client),"client cannot export")
	var future := Store.read(source);future.version=24
	var future_path := Paths.path("future.json");write(future_path,JSON.stringify(future))
	var future_raw := FileAccess.get_file_as_string(future_path)
	check(not Bundle.export_v23_copy(future_path,Paths.path("future-output"),runtime) and FileAccess.get_file_as_string(future_path)==future_raw,"future source preserved and refused")
	var corrupt := Paths.path("corrupt.json");write(corrupt,"broken")
	check(not Bundle.export_v23_copy(corrupt,Paths.path("corrupt-output"),runtime) and FileAccess.get_file_as_string(corrupt)=="broken","corrupt source preserved and refused")
	check(Store.valid(Store.read(source)) and FileAccess.get_file_as_string(source)==raw,"rollback source remains v23-readable")
	runtime.free();restored.free();client.free()
	quit(1 if failures else 0)
