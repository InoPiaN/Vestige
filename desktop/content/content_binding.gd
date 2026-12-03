extends RefCounted
## Builds a private, inactive runtime; never mutates an existing runtime or activates a batch.
const Registry = preload("res://content/content_registry.gd")
const Runtime = preload("res://core/module_runtime.gd")
const Adapter = preload("res://content/interaction_content.gd")
static func build(definitions: Array, adapters: Dictionary, role: String, test_mode: bool = false) -> Dictionary:
	var registry = Registry.new(test_mode)
	var validation: Dictionary = registry.register_batch(definitions)
	if not validation.accepted: return {"accepted":false, "code":validation.code}
	if role not in ["single", "server", "client"] or adapters.size() != validation.order.size():
		return {"accepted":false, "code":"binding_shape"}
	# Validate every trusted binding before touching lifecycle/state.
	var seen := {}
	for id in validation.order:
		var adapter: Variant = adapters.get(id)
		var entry: Dictionary = registry.definition(id)
		if not adapter is Adapter or seen.has(adapter) or adapter._bound:
			return {"accepted":false, "code":"adapter_instance"}
		seen[adapter] = true
		var needs: Array[String] = []
		for dep in entry.dependencies: needs.append(dep.content_id)
		var actual := Array(adapter.dependencies())
		needs.sort()
		actual.sort()
		if adapter.module_id() != id or adapter.adapter_key() != entry.adapter or adapter.state_version() != entry.state_schema_version or actual != needs:
			return {"accepted":false, "code":"adapter_contract"}
	var runtime = Runtime.new(role)
	for id in validation.order:
		if not runtime.register_module(adapters[id]):
			runtime.shutdown()
			runtime.free()
			return {"accepted":false, "code":"runtime_registration"}
	for id in validation.order: adapters[id].bind_authority(role)
	return {"accepted":true, "code":"bound", "runtime":runtime, "order":validation.order, "registry":registry}
