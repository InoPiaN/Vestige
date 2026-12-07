extends RefCounted
## Generalizes main-story-director-v1@3eba79d; no chapter count or lore in logic.
const Contract = preload("res://story/main_story_contract.gd")
static func apply_event(d: Dictionary, state: Dictionary, scene: String, choice: String = "") -> Dictionary:
	var progress := Contract.project(d,state)
	if progress.is_empty(): return {"accepted":false,"reason":"invalid_state"}
	var reason := Contract._reason(d,progress,scene,choice)
	if reason != "ok": return {"accepted":false,"reason":reason}
	var candidate := state.duplicate(true)
	candidate.events.append({"scene":scene,"choice":choice})
	return {"accepted":true,"reason":"completed","state":candidate}
