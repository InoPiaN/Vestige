extends "res://content/interaction_content.gd"
const Interaction = preload("res://story/chapter1_interaction_adapter.gd")
const ID := "chapter1.diary"
const TARGET := "last_promise"
func module_id() -> String: return ID
func adapter_key() -> String: return "chapter1.diary_adapter"
func _interact(world: Dictionary, actor: String, life: String, target: String) -> Dictionary:
	if target != TARGET: return {"recorded":false, "message":"등록된 조사 대상이 아닙니다."}
	return Interaction.execute(world, actor, target, _authority, life)
func _read_state(person: Dictionary) -> Dictionary:
	return person.get("story", {}).get("evidence", {}).get(TARGET, {})
static func definition() -> Dictionary:
	return {"content_id":ID, "content_version":1, "state_schema_version":1,
		"test_only":false, "approval_status":"approved", "dependencies":[],
		"definitions":[], "references":[],
		"canon_sources":[{"path":"docs/story/CHAPTER_I_IMPLEMENTATION.md", "decision_id":"E01", "revision":"ad3eea60808c88d96148e43248d12d32fde871cf"}],
		"state_scope":{"owner":"person", "lifetime":"life", "visibility":"private"},
		"adapter":"chapter1.diary_adapter", "migration":{"policy":"reject_preserve"}}
