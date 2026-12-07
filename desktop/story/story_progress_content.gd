extends "res://content/interaction_content.gd"
## Composition-owned adapter; Runtime owns progress, not world/person legacy fields.
## submit is a trusted server event boundary, NOT an RPC accepting arbitrary scenes.
const Contract = preload("res://story/main_story_contract.gd")
const Director = preload("res://story/main_story_director.gd")
var _definition: Dictionary
func _init(definition: Dictionary = {}) -> void: _definition = definition.duplicate(true)
func module_id() -> String: return _definition.get("id", "")
func adapter_key() -> String: return "story.progress_adapter"
func state_version() -> int: return Contract.SCHEMA_VERSION
func initial_state() -> Dictionary: return {"people":{}}
func valid_state(state: Dictionary) -> bool:
	if not Contract.valid_definition(_definition) or state.size() != 1 or not state.get("people") is Dictionary: return false
	for actor in state.people:
		if not actor is String or actor.is_empty() or not state.people[actor] is Dictionary: return false
		for life in state.people[actor]:
			if not life is String or life.is_empty() or not state.people[actor][life] is Dictionary: return false
			if Contract.project(_definition,state.people[actor][life]).is_empty(): return false
	return true
func reduce(state: Dictionary, event: Dictionary) -> Dictionary:
	if not available() or _authority not in ["single","server"] or event.get("type") != "story.complete_scene": return {"accepted":false}
	var p: Dictionary = event.get("payload",{})
	for key in ["actor","life","scene","choice"]:
		if not p.get(key) is String: return {"accepted":false}
	if p.actor.is_empty() or p.life.is_empty(): return {"accepted":false}
	var progress: Dictionary = state.people.get(p.actor,{}).get(p.life,Contract.initial_state(_definition))
	var result := Director.apply_event(_definition,progress,p.scene,p.choice)
	if not result.accepted: return result
	var candidate := state.duplicate(true)
	if not candidate.people.has(p.actor): candidate.people[p.actor] = {}
	candidate.people[p.actor][p.life] = result.state
	return {"accepted":true,"state":candidate}
func submit(runtime: Node, world: Dictionary, actor: String, life: String, request_id: String, scene: String, choice: String = "") -> bool:
	if not _allowed(world,actor,life): return false
	# Runtime must contain this exact adapter; role alone is not a binding capability.
	if runtime._modules.get(module_id()) != self: return false
	return runtime.dispatch(module_id(),{"id":request_id,"type":"story.complete_scene","payload":{"actor":actor,"life":life,"scene":scene,"choice":choice}})
func progress(runtime: Node, world: Dictionary, actor: String, life: String) -> Dictionary:
	if not _allowed(world,actor,life) or runtime._modules.get(module_id()) != self: return {}
	var state: Dictionary = runtime.state_for(module_id())
	return state.get("people",{}).get(actor,{}).get(life,Contract.initial_state(_definition)).duplicate(true)
func definition() -> Dictionary:
	var symbols: Array = []
	var refs: Array = []
	for chapter in _definition.chapters:
		if chapter.status == "approved": symbols.append({"id":chapter.id,"type":"story_chapter","approval_status":"approved"})
	for scene in _definition.scenes:
		if scene.status != "approved": continue
		symbols.append({"id":scene.id,"type":"story_scene","approval_status":"approved"})
		refs.append({"id":scene.chapter,"type":"story_chapter"})
		for dep in scene.requires: refs.append({"id":dep,"type":"story_scene"})
	return {"content_id":module_id(),"content_version":_definition.version,"state_schema_version":state_version(),"test_only":_definition.test_only,"approval_status":"approved","adapter":adapter_key(),"dependencies":[],"definitions":symbols,"references":refs,"canon_sources":[{"path":"docs/handoffs/p6-story-progression.md","decision_id":"P6 progression contract (not scene approval)","revision":"schema2"}],"migration":{"policy":"reject_preserve"},"state_scope":{"owner":"person","lifetime":"life","visibility":"private"}}
