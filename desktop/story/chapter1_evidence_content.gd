extends "res://content/interaction_content.gd"
## Parameterized legacy evidence adapter; source facts and rules remain authoritative below.
const Interaction = preload("res://story/chapter1_interaction_adapter.gd")
const Investigation = preload("res://story/chapter1_investigation.gd")
var _identity: String
var _target: String
func _init(identity: String, target: String) -> void:
	_identity = identity
	_target = target
func module_id() -> String: return _identity
func adapter_key() -> String: return _identity + "_adapter"
func preview(world: Dictionary, actor: String, target: String) -> bool:
	var candidate: Dictionary = Interaction.candidate(world,actor)
	return target == _target and candidate.get("target_id","")==_target and candidate.get("can_collect",false)
func _interact(world: Dictionary, actor: String, life: String, target: String) -> Dictionary:
	if target != _target: return {"recorded":false,"message":"등록된 조사 대상이 아닙니다."}
	var already: bool = Investigation.has_evidence(world.people[actor],target)
	var result: Dictionary = Interaction.execute(world,actor,target,_authority,life)
	result["status"] = "recorded" if result.recorded else ("duplicate" if already else "prerequisite")
	return result
func _read_state(person: Dictionary) -> Dictionary:
	return person.get("story",{}).get("evidence",{}).get(_target,{})
static func make_target(identity: String, target: String) -> Dictionary:
	var clue: Dictionary = Investigation.EVIDENCE[target]
	return {"id":target,"owner":identity,"region":"village","x":clue.x,"y":clue.y,
		"radius":Investigation.RADIUS,"priority":100,"adapter":identity+"_adapter",
		"source":clue.source,"precondition":"adapter"}
static func make_definition(identity: String, logical_id: String) -> Dictionary:
	return {"content_id":identity,"content_version":1,"state_schema_version":1,
		"test_only":false,"approval_status":"approved","dependencies":[],"definitions":[],"references":[],
		"canon_sources":[{"path":"docs/story/CHAPTER_I_IMPLEMENTATION.md","decision_id":logical_id,"revision":"ad3eea60808c88d96148e43248d12d32fde871cf"}],
		"state_scope":{"owner":"person","lifetime":"life","visibility":"private"},
		"adapter":identity+"_adapter","migration":{"policy":"reject_preserve"}}
