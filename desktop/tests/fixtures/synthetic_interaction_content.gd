extends "res://content/interaction_content.gd"
var invalid_state := false
func module_id() -> String: return "test.interaction"
func adapter_key() -> String: return "test.interaction_adapter"
func valid_state(state: Dictionary) -> bool: return not invalid_state and state.is_empty()
func _interact(world: Dictionary, actor: String, _life: String, target: String) -> Dictionary:
	if target != "fixture": return {"recorded":false, "message":"unknown"}
	var events: Array = world.people[actor].events
	if "synthetic interaction" in events: return {"recorded":false, "message":"duplicate"}
	events.append("synthetic interaction")
	return {"recorded":true, "message":"fixture"}
func _read_state(person: Dictionary) -> Dictionary:
	return {"seen":"synthetic interaction" in person.events}
static func definition() -> Dictionary:
	var data: Dictionary = preload("res://story/chapter1_diary_content.gd").definition().duplicate(true)
	data.content_id = "test.interaction"
	data.adapter = "test.interaction_adapter"
	data.test_only = true
	data.canon_sources = [{"path":"synthetic fixture", "decision_id":"fixture", "revision":"1"}]
	return data
