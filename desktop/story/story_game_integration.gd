extends RefCounted
## Short-lived composition over existing Binding/Runtime; no second registry or event bus.
const Binding = preload("res://content/content_binding.gd")
const Adapter = preload("res://story/story_progress_content.gd")
const Contract = preload("res://story/main_story_contract.gd")
const Archive = preload("res://story/story_archive.gd")
static func open(world: Dictionary, entries: Array, role: String, test_mode: bool = false) -> Dictionary:
	if not Archive.valid_world(world): return {"accepted":false,"reason":"invalid_archive"}
	var adapters := {}
	var metadata: Array = []
	for entry in entries:
		if not entry is Dictionary or not entry.get("definition") is Dictionary or not entry.get("routes") is Array or not entry.get("presentation") is Dictionary: return {"accepted":false}
		var d: Dictionary = entry.definition
		if not Contract.valid_definition(d) or adapters.has(d.id): return {"accepted":false}
		var route_keys := {}
		for route in entry.routes:
			if not route is Dictionary or route.get("kind") not in ["investigation","dialogue","evidence","record"]: return {"accepted":false}
			for key in ["key","scene","choice"]:
				if not route.get(key) is String: return {"accepted":false}
			var route_key: String = route.kind + ":" + route.key
			if route.key.is_empty() or route_keys.has(route_key): return {"accepted":false}
			route_keys[route_key] = true
			var found := false
			for scene in d.scenes:
				if scene.id == route.scene and scene.status == "approved":
					found = (scene.choices.is_empty() and route.choice.is_empty()) or route.choice in scene.choices
			if not found: return {"accepted":false}
		var adapter = Adapter.new(d)
		adapters[d.id] = adapter
		metadata.append(adapter.definition())
	var bound := Binding.build(metadata,adapters,role,test_mode)
	if not bound.accepted: return bound
	if world.has("story_archive") and not bound.runtime.restore(world.story_archive.snapshot):
		close(bound)
		return {"accepted":false,"reason":"incompatible_archive"}
	for id in bound.order:
		var enabled := true
		for entry in entries:
			if entry.definition.id == id: enabled = entry.get("enabled",true)
		if not enabled: continue
		if not bound.runtime.enable_module(id):
			close(bound)
			return {"accepted":false}
	bound.adapters = adapters
	return bound
static func close(bound: Dictionary) -> void:
	if bound.has("runtime"):
		bound.runtime.shutdown()
		bound.runtime.free()
static func prepare(world: Dictionary, entries: Array, role: String, actor: String, life: String, kind: String, key: String, test_mode: bool = false) -> Dictionary:
	# Caller has already verified the domain action. Never called directly by an RPC.
	if role not in ["single","server"] or life.is_empty(): return {"accepted":false,"reason":"authority"}
	var person: Dictionary = world.get("people",{}).get(actor,{})
	if person.get("life") != life or not person.get("alive",false) or person.get("offline",true): return {"accepted":false,"reason":"life"}
	var bound := open(world,entries,role,test_mode)
	if not bound.accepted: return bound
	var changed := false
	for entry in entries:
		for route in entry.routes:
			if route.kind != kind or route.key != key: continue
			var adapter = bound.adapters[entry.definition.id]
			# Canonical per-scene receipt; identities never leave authoritative archive.
			var receipt := JSON.stringify([actor,life,route.scene]).sha256_text()
			if adapter.submit(bound.runtime,world,actor,life,receipt,route.scene,route.choice): changed = true
	var result := {"accepted":true,"changed":changed}
	if changed: result.archive = {"schema":1,"revision":Archive.revision(world)+1,"snapshot":bound.runtime.snapshot()}
	close(bound)
	return result
static func view(world: Dictionary, entries: Array, role: String, actor: String, life: String, test_mode: bool = false) -> Array:
	if world.get("people",{}).get(actor,{}).get("life") != life: return []
	var bound := open(world,entries,role,test_mode)
	if not bound.accepted: return [{"title":"이야기 기록","notice":"지금은 진행 기록을 확인할 수 없습니다.","completed":[],"objectives":[],"knowledge":[]}]
	var output: Array = []
	for entry in entries:
		var labels: Dictionary = entry.presentation
		if not labels.get("title") is String or labels.title.is_empty(): continue
		var adapter = bound.adapters[entry.definition.id]
		var state: Dictionary = bound.runtime.state_for(entry.definition.id).people.get(actor,{}).get(life,Contract.initial_state(entry.definition))
		var p := Contract.project(entry.definition,state)
		if p.is_empty(): continue
		var row := {"title":labels.title,"notice":"다음 행동을 확인해 주세요.","completed":[],"objectives":[],"knowledge":[]}
		for scene in entry.definition.scenes:
			if scene.status != "approved": continue
			if p.completed.has(scene.id):
				if labels.get("scenes",{}).has(scene.id): row.completed.append(labels.scenes[scene.id])
				for fact in labels.get("knowledge",{}).get(scene.id,[]):
					if fact is String and fact not in row.knowledge: row.knowledge.append(fact)
			elif adapter.available() and Contract._reason(entry.definition,p,scene.id,scene.choices[0] if not scene.choices.is_empty() else "") == "ok":
				if labels.get("objectives",{}).has(scene.id): row.objectives.append(labels.objectives[scene.id])
		if not adapter.available(): row.notice = "지금은 이 이야기를 진행할 수 없습니다."
		elif p.complete: row.notice = "현재 이야기의 진행을 마쳤습니다."
		elif row.objectives.is_empty(): row.notice = "지금 확인할 수 있는 다음 행동이 없습니다."
		output.append(row)
	close(bound)
	return output
static func mapped(entries: Array, kind: String, key: String) -> bool:
	for entry in entries:
		for route in entry.routes:
			if route.kind == kind and route.key == key: return true
	return false
static func notebook(rows: Array) -> String:
	var text := "이야기 진행\n────────────────────\n"
	if rows.is_empty(): return text + "현재 안내할 수 있는 이야기가 없습니다."
	for row in rows:
		text += "\n" + String(row.get("title","이야기")) + "\n" + String(row.get("notice","")) + "\n"
		for item in row.get("objectives",[]): text += "다음 행동 · " + String(item) + "\n"
		for item in row.get("completed",[]): text += "완료 · " + String(item) + "\n"
		for item in row.get("knowledge",[]): text += "확인한 내용 · " + String(item) + "\n"
	return text
