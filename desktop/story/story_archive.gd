extends RefCounted
## Optional v23 namespace. Runtime snapshot; never stores executable definitions.
const Runtime = preload("res://core/module_runtime.gd")
static func valid_world(w: Dictionary) -> bool:
	if not w.has("story_archive"): return true
	var a: Variant = w.story_archive
	if not a is Dictionary or a.size() != 3 or a.get("schema") != 1: return false
	if not _integer(a.get("revision")) or not a.get("snapshot") is Dictionary: return false
	var s: Dictionary = a.snapshot
	if s.size() != 2 or s.get("format_version") != 1 or not s.get("modules") is Dictionary: return false
	if not Runtime.json_value(a): return false
	for id in s.modules:
		var m: Variant = s.modules[id]
		if not id is String or id.is_empty() or not m is Dictionary or m.size() != 3: return false
		if m.get("state_version") != 2 or not m.get("state") is Dictionary or m.state.size() != 1 or not m.state.get("people") is Dictionary: return false
		if not m.get("processed_event_ids") is Array or m.processed_event_ids.size() > Runtime.MAX_RECEIPTS: return false
		var receipts := {}
		for receipt in m.processed_event_ids:
			if not receipt is String or receipt.is_empty() or receipts.has(receipt): return false
			receipts[receipt] = true
		for actor in m.state.people:
			if not actor is String or actor.is_empty() or not m.state.people[actor] is Dictionary: return false
			for life in m.state.people[actor]:
				if not life is String or life.is_empty(): return false
				var p: Variant = m.state.people[actor][life]
				if not p is Dictionary or p.size() != 4 or p.get("schema_version") != 2 or p.get("story_id") != id: return false
				if not _integer(p.get("definition_version")) or p.definition_version < 1 or not p.get("events") is Array: return false
				var seen := {}
				for event in p.events:
					if not event is Dictionary or event.size() != 2 or not event.get("scene") is String or event.scene.is_empty() or not event.get("choice") is String or seen.has(event.scene): return false
					seen[event.scene] = true
	return true
static func _integer(v: Variant) -> bool:
	return (v is int or v is float) and is_finite(float(v)) and v >= 0 and v == floor(v)
static func revision(w: Dictionary) -> int: return int(w.get("story_archive",{}).get("revision",0))
static func commit(world: Dictionary, candidate: Dictionary, path: String, writer: Callable) -> bool:
	if not valid_world(world) or not valid_world(candidate) or revision(candidate) != revision(world) + 1: return false
	# Same main-thread transaction rule as P5: no await or externally supplied writer in gameplay.
	if not writer.call(candidate,path): return false
	world.clear()
	world.merge(candidate,true)
	return true
static func redact(snapshot: Dictionary) -> void:
	snapshot.erase("story_archive")
	for person in snapshot.get("people",{}).values(): person.erase("main_story")
