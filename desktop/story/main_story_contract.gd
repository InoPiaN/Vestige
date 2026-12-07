extends RefCounted
## Derived from 59544aa/3eba79d: validate before mutation, reject duplicate events.
## Schema 2 is separate from legacy person.main_story; no implicit migration.
const Registry = preload("res://content/content_registry.gd")
const Runtime = preload("res://core/module_runtime.gd")
const SCHEMA_VERSION := 2

static func valid_definition(d: Dictionary) -> bool:
	if not Runtime.json_value(d) or not Registry._id(d.get("id")): return false
	if not d.get("version") is int or d.version < 1 or not d.get("test_only") is bool: return false
	if not d.get("chapters") is Array or d.chapters.is_empty(): return false
	if not d.get("scenes") is Array or d.scenes.is_empty(): return false
	var chapters := {}
	var scenes := {}
	var ids := {d.id:true}
	for c in d.chapters:
		if not c is Dictionary or not Registry._id(c.get("id")) or ids.has(c.id) or not c.id.begins_with(d.id + "."): return false
		if c.get("status") not in ["approved", "placeholder", "blocked"]: return false
		if not _ids(c.get("required")) or c.required.is_empty(): return false
		ids[c.id] = true
		chapters[c.id] = chapters.size()
	for s in d.scenes:
		if not s is Dictionary or not Registry._id(s.get("id")) or ids.has(s.id) or not s.id.begins_with(d.id + "."): return false
		if not chapters.has(s.get("chapter")) or s.get("status") not in ["approved", "placeholder", "blocked"]: return false
		if not _ids(s.get("requires")) or not _ids(s.get("choices")): return false
		if not s.get("when") is Dictionary: return false
		ids[s.id] = true
		scenes[s.id] = s
	for c in d.chapters:
		for id in c.required:
			if not scenes.has(id) or scenes[id].chapter != c.id: return false
	for s in d.scenes:
		for dep in s.requires:
			if not scenes.has(dep) or chapters[scenes[dep].chapter] > chapters[s.chapter]: return false
		for dep in s.when:
			if dep not in s.requires or s.when[dep] not in scenes[dep].choices: return false
	# Includes choice-source edges because every choice source must be a prerequisite.
	var visited := {}
	while visited.size() < scenes.size():
		var changed := false
		for id in scenes:
			if visited.has(id): continue
			var ready := true
			for dep in scenes[id].requires:
				if not visited.has(dep): ready = false
			if ready:
				visited[id] = true
				changed = true
		if not changed: return false
	# Mandatory paths must not require contradictory selections from one scene.
	var required_choices := {}
	var pending: Array = []
	for chapter in d.chapters: pending.append_array(chapter.required)
	var checked := {}
	while not pending.is_empty():
		var id: String = pending.pop_back()
		if checked.has(id): continue
		checked[id] = true
		pending.append_array(scenes[id].requires)
		for source in scenes[id].when:
			var choice: String = scenes[id].when[source]
			if required_choices.has(source) and required_choices[source] != choice: return false
			required_choices[source] = choice
	return true

static func _ids(value: Variant) -> bool:
	if not value is Array: return false
	var seen := {}
	for id in value:
		if not Registry._id(id) or seen.has(id): return false
		seen[id] = true
	return true

static func initial_state(d: Dictionary) -> Dictionary:
	return {"schema_version":SCHEMA_VERSION,"definition_version":d.version,"story_id":d.id,"events":[]}

static func project(d: Dictionary, state: Dictionary) -> Dictionary:
	if not valid_definition(d) or not Runtime.json_value(state): return {}
	if state.size() != 4 or state.get("schema_version") != SCHEMA_VERSION or state.get("definition_version") != d.version or state.get("story_id") != d.id: return {}
	if not state.get("events") is Array or state.events.size() > d.scenes.size(): return {}
	var p := {"chapter_index":0,"completed":{},"choices":{},"complete":false}
	for event in state.events:
		if not event is Dictionary or event.size() != 2 or not event.get("scene") is String or not event.get("choice") is String: return {}
		if _reason(d,p,event.scene,event.choice) != "ok": return {}
		p.completed[event.scene] = true
		if not event.choice.is_empty(): p.choices[event.scene] = event.choice
		var chapter: Dictionary = d.chapters[p.chapter_index]
		var done := true
		for id in chapter.required:
			if not p.completed.has(id): done = false
		if done:
			p.chapter_index += 1
			p.complete = p.chapter_index == d.chapters.size()
	return p

static func _reason(d: Dictionary, p: Dictionary, scene: String, choice: String) -> String:
	if p.completed.has(scene): return "already_completed"
	if p.complete: return "story_complete"
	var selected := {}
	for s in d.scenes:
		if s.id == scene: selected = s
	if selected.is_empty(): return "unknown_scene"
	var c: Dictionary = d.chapters[p.chapter_index]
	if selected.chapter != c.id: return "wrong_chapter"
	if c.status != "approved" or selected.status != "approved": return "unapproved"
	for dep in selected.requires:
		if not p.completed.has(dep): return "prerequisite"
	for dep in selected.when:
		if p.choices.get(dep) != selected.when[dep]: return "branch"
	if (selected.choices.is_empty() and not choice.is_empty()) or (not selected.choices.is_empty() and choice not in selected.choices): return "choice"
	return "ok"
