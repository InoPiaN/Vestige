extends RefCounted
## Trusted composition-time metadata only. No lifecycle, save, RPC or content loading.
const Runtime = preload("res://core/module_runtime.gd")
var _entries: Dictionary = {}
var _test_mode: bool

func _init(test_mode: bool = false) -> void: _test_mode = test_mode

static func _id(value: Variant) -> bool:
	if not value is String: return false
	var regex := RegEx.new()
	regex.compile("^[a-z][a-z0-9_]*(\\.[a-z][a-z0-9_]*)+$")
	return regex.search(value) != null

static func _positive(value: Variant) -> bool:
	return value is int and value > 0

static func _error(code: String, subject: String) -> Dictionary:
	return {"accepted":false, "code":code, "subject":subject, "order":[]}

func definition(id: String) -> Dictionary: return _entries.get(id, {}).duplicate(true)

func register_batch(batch: Array) -> Dictionary:
	# Validate the complete candidate graph before committing any metadata.
	var candidate := _entries.duplicate(true)
	var added: Array[String] = []
	for raw in batch:
		if not raw is Dictionary or not Runtime.json_value(raw): return _error("schema", "batch")
		var entry: Dictionary = raw.duplicate(true)
		if not _id(entry.get("content_id")): return _error("invalid_id", "content_id")
		var id: String = entry.content_id
		if candidate.has(id): return _error("duplicate", id)
		if not _positive(entry.get("content_version")) or not _positive(entry.get("state_schema_version")):
			return _error("version", id)
		if not entry.get("test_only") is bool: return _error("schema", id)
		if entry.get("approval_status") != "approved": return _error("approval", id)
		if entry.test_only and not _test_mode: return _error("test_content", id)
		for key in ["dependencies", "definitions", "references", "canon_sources"]:
			if not entry.get(key) is Array: return _error("schema", id + ":" + key)
		if entry.canon_sources.is_empty(): return _error("source", id)
		for source in entry.canon_sources:
			if not source is Dictionary: return _error("source", id)
			for key in ["path", "decision_id", "revision"]:
				if not source.get(key) is String or source[key].strip_edges().is_empty(): return _error("source", id)
		if not _id(entry.get("adapter")): return _error("adapter", id)
		if not entry.get("migration") is Dictionary or entry.migration.get("policy") != "reject_preserve":
			return _error("migration", id)
		if not entry.get("state_scope") is Dictionary: return _error("scope", id)
		var scope: Dictionary = entry.state_scope
		if scope.get("owner") not in ["person", "world"] or scope.get("lifetime") not in ["life", "world"] or scope.get("visibility") not in ["private", "public"]:
			return _error("scope", id)
		if (scope.owner == "person" and scope.lifetime != "life") or (scope.owner == "world" and scope.lifetime != "world"):
			return _error("scope", id)
		candidate[id] = entry
		added.append(id)
	var symbols := {}
	var dependencies := {}
	var ids: Array = candidate.keys()
	ids.sort()
	for id in ids:
		var entry: Dictionary = candidate[id]
		var needs: Array[String] = []
		for dep in entry.dependencies:
			if not dep is Dictionary or not _id(dep.get("content_id")): return _error("dependency", id)
			var target: String = dep.content_id
			if not _positive(dep.get("min_version")) or not _positive(dep.get("max_version")) or dep.min_version > dep.max_version:
				return _error("dependency_version", id)
			if target in needs: return _error("duplicate_dependency", id)
			if not candidate.has(target): return _error("missing_dependency", target)
			var version: int = candidate[target].content_version
			if version < dep.min_version or version > dep.max_version: return _error("incompatible_dependency", target)
			if not entry.test_only and candidate[target].test_only: return _error("test_dependency", target)
			needs.append(target)
		dependencies[id] = needs
		for item in entry.definitions:
			if not item is Dictionary or not _id(item.get("id")) or not item.get("type") is String or item.type.is_empty():
				return _error("definition", id)
			if not item.id.begins_with(id + "."): return _error("namespace", item.id)
			if item.get("approval_status") != "approved": return _error("definition_approval", item.id)
			if symbols.has(item.id): return _error("duplicate_definition", item.id)
			symbols[item.id] = {"owner":id, "type":item.type}
	for id in ids:
		for ref in candidate[id].references:
			if not ref is Dictionary or not _id(ref.get("id")) or not ref.get("type") is String:
				return _error("reference", id)
			if not symbols.has(ref.id): return _error("missing_reference", ref.id)
			var symbol: Dictionary = symbols[ref.id]
			if symbol.type != ref.type: return _error("reference_type", ref.id)
			if symbol.owner != id and symbol.owner not in dependencies[id]: return _error("undeclared_dependency", ref.id)
	# Deterministic topological order, independent of batch order.
	var order: Array[String] = []
	while order.size() < ids.size():
		var progressed := false
		for id in ids:
			if id in order: continue
			var ready := true
			for dep in dependencies[id]:
				if dep not in order: ready = false
			if ready:
				order.append(id)
				progressed = true
		if not progressed: return _error("dependency_cycle", "batch")
	_entries = candidate
	var registration_order: Array[String] = []
	for id in order:
		if id in added: registration_order.append(id)
	return {"accepted":true, "code":"registered", "subject":"", "order":registration_order}
