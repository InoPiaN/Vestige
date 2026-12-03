extends "res://content/dialogue_content.gd"
const Bridge = preload("res://story/chapter1_bridge.gd")
const Evidence = preload("res://story/chapter1_evidence_content.gd")
const ID := "chapter1.dialogue"
var review_content
func module_id() -> String: return ID
func adapter_key() -> String: return "chapter1.dialogue_adapter"
func _talk(world: Dictionary, actor: String, npc: String, choice: String, active: String) -> Dictionary:
	var review_enabled: bool = review_content != null and review_content.available()
	if choice.begins_with("verify_") and not review_enabled: return {}
	var reply: Dictionary = Bridge.talk(world,actor,npc,choice,active)
	if not review_enabled and not reply.is_empty():
		reply.choices = reply.choices.filter(func(item): return not String(item.id).begins_with("verify_"))
	return reply
static func definition() -> Dictionary: return Evidence.make_definition(ID,"E08")
