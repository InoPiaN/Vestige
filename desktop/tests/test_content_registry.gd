extends SceneTree
const Registry = preload("res://content/content_registry.gd")
const Runtime = preload("res://core/module_runtime.gd")
const Observation = preload("res://tests/fixtures/observation_module.gd")
const Store = preload("res://core/module_store.gd")
const Paths = preload("res://tests/fixtures/test_paths.gd")
var failures := 0
func check(ok: bool, label: String) -> void:
	if ok: print("PASS: ", label)
	else:
		failures += 1
		push_error(label)
func entry(id: String) -> Dictionary:
	return {"content_id":id, "content_version":1, "state_schema_version":1,
		"test_only":true, "approval_status":"approved", "dependencies":[],
		"definitions":[{"id":id + ".record", "type":"evidence", "approval_status":"approved"}],
		"references":[], "canon_sources":[{"path":"synthetic fixture", "decision_id":"fixture", "revision":"1"}],
		"state_scope":{"owner":"person", "lifetime":"life", "visibility":"private"},
		"adapter":"test.observation", "migration":{"policy":"reject_preserve"}}
func dependency(id: String) -> Dictionary:
	return {"content_id":id, "min_version":1, "max_version":1}
func reject(batch: Array, code: String) -> void:
	var registry = Registry.new(true)
	var result: Dictionary = registry.register_batch(batch)
	check(not result.accepted and result.code == code and registry.definition("test.a").is_empty(), code + " rejects entire batch")
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var a := entry("test.a")
	var b := entry("test.b")
	b.dependencies = [dependency("test.a")]
	b.references = [{"id":"test.a.record", "type":"evidence"}]
	var registry = Registry.new(true)
	var result: Dictionary = registry.register_batch([b, a])
	check(result.accepted and result.order == ["test.a", "test.b"], "deterministic dependency order")
	check(Registry.new(true).register_batch([a,b]).order == result.order, "input order independent")
	check(not Registry.new().register_batch([a]).accepted, "production excludes synthetic fixture")
	check(not registry.register_batch([a]).accepted and registry.definition("test.a") == a, "duplicate preserves existing entry")
	var copy: Dictionary = registry.definition("test.a")
	copy.definitions.clear()
	check(registry.definition("test.a").definitions.size() == 1, "returned metadata is isolated")
	var changed := a.duplicate(true)
	changed.approval_status = "draft"
	reject([changed], "approval")
	changed.approval_status = "blocked"
	reject([changed], "approval")
	changed = a.duplicate(true)
	changed.definitions[0].approval_status = "draft"
	reject([changed], "definition_approval")
	reject([a,a], "duplicate")
	reject([b], "missing_dependency")
	changed = b.duplicate(true)
	changed.dependencies[0].min_version = 2
	changed.dependencies[0].max_version = 3
	reject([a,changed], "incompatible_dependency")
	changed = a.duplicate(true)
	changed.dependencies = [dependency("test.b")]
	reject([changed,b], "dependency_cycle")
	changed = b.duplicate(true)
	changed.references[0].id = "test.a.missing"
	reject([a,changed], "missing_reference")
	changed.references[0] = {"id":"test.a.record", "type":"dialogue"}
	reject([a,changed], "reference_type")
	changed = b.duplicate(true)
	changed.dependencies = []
	reject([a,changed], "undeclared_dependency")
	changed = a.duplicate(true)
	changed.definitions.append(changed.definitions[0].duplicate(true))
	reject([changed], "duplicate_definition")
	changed = a.duplicate(true)
	changed.definitions[0].id = "other.a.record"
	reject([changed], "namespace")
	changed = a.duplicate(true)
	changed.content_version = 1.5
	reject([changed], "version")
	changed = a.duplicate(true)
	changed.canon_sources = []
	reject([changed], "source")
	changed = a.duplicate(true)
	changed.state_scope.lifetime = "world"
	reject([changed], "scope")
	changed = a.duplicate(true)
	changed.migration.policy = "reset"
	reject([changed], "migration")
	changed = b.duplicate(true)
	changed.test_only = false
	reject([a,changed], "test_dependency")
	check(registry.register_batch([]).accepted, "empty batch is no-op")
	var incremental = Registry.new(true)
	check(incremental.register_batch([a]).accepted and incremental.register_batch([b]).order == ["test.b"], "incremental registration resolves existing dependency")
	var bad := entry("test.c")
	bad.references = [{"id":"test.a.absent", "type":"evidence"}]
	check(not registry.register_batch([bad]).accepted and registry.definition("test.a") == a and registry.definition("test.c").is_empty(), "failed incremental batch preserves registry")
	var detached := entry("test.detached")
	var detached_registry = Registry.new(true)
	detached_registry.register_batch([detached])
	detached.definitions.clear()
	check(detached_registry.definition("test.detached").definitions.size() == 1, "input metadata is copied")
	changed = a.duplicate(true)
	changed.dependencies = [dependency("test.a")]
	reject([changed], "dependency_cycle")
	changed = a.duplicate(true)
	changed.adapter = ""
	reject([changed], "adapter")
	changed = a.duplicate(true)
	changed.references = ["invalid"]
	reject([changed], "reference")
	# Composition test: bind an existing trusted fixture adapter, not a new runtime.
	var runtime = Runtime.new()
	var modules := {}
	for id in result.order:
		var module = Observation.new()
		module.identity = id
		for dep in registry.definition(id).dependencies: module.needs.append(dep.content_id)
		modules[id] = module
		check(runtime.register_module(module), "reuse Runtime registration " + id)
	check(not runtime.enable_module("test.b"), "Runtime enforces active dependency")
	check(runtime.enable_module("test.a") and runtime.enable_module("test.b"), "ordered activation")
	check(runtime.enable_module("test.b") and modules["test.b"].enables == 1, "duplicate activation is idempotent")
	var event := {"id":"one", "type":"observation.record", "payload":{"target":"synthetic"}}
	check(runtime.dispatch("test.b",event) and not runtime.dispatch("test.b",event), "reuse event deduplication")
	check(not runtime.disable_module("test.a"), "Runtime protects active dependent")
	check(runtime.disable_module("test.b") and runtime.disable_module("test.a"), "reverse disable")
	check(runtime.state_for("test.b").observed == ["synthetic"], "disabled state preserved")
	check(runtime.enable_module("test.a") and runtime.enable_module("test.b") and modules["test.b"].enables == 2, "reactivation uses existing lifecycle")
	runtime.disable_module("test.b")
	runtime.disable_module("test.a")
	var path := Paths.path("content.json")
	check(Store.save(runtime,path), "reuse Store isolated save")
	var restored = Runtime.new()
	for id in result.order:
		var module = Observation.new()
		module.identity = id
		for dep in registry.definition(id).dependencies: module.needs.append(dep.content_id)
		restored.register_module(module)
	check(Store.restore(restored,path) and restored.snapshot() == runtime.snapshot(), "reuse Store restore")
	var separate = Runtime.new()
	var separate_module = Observation.new()
	separate_module.identity = "test.b"
	separate.register_module(separate_module)
	check(separate.state_for("test.b").observed.is_empty(), "separate owner runtime has no inherited state")
	runtime.free()
	restored.free()
	separate.free()
	DirAccess.remove_absolute(path)
	quit(1 if failures else 0)
