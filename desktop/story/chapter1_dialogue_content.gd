extends "res://content/dialogue_content.gd"
const Bridge = preload("res://story/chapter1_bridge.gd")
const Evidence = preload("res://story/chapter1_evidence_content.gd")
const ID := "chapter1.dialogue"
func module_id() -> String: return ID
func adapter_key() -> String: return "chapter1.dialogue_adapter"
func _talk(world: Dictionary, actor: String, npc: String, choice: String, active: String) -> Dictionary:
	return Bridge.talk(world,actor,npc,choice,active)
static func definition() -> Dictionary: return Evidence.make_definition(ID,"E08")
