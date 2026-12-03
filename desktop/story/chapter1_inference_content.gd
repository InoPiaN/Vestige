extends "res://content/inference_content.gd"
const Bridge = preload("res://story/chapter1_bridge.gd")
const Evidence = preload("res://story/chapter1_evidence_content.gd")
const ID := "chapter1.inferences"
func module_id() -> String: return ID
func adapter_key() -> String: return "chapter1.inferences_adapter"
func _combine(world: Dictionary, actor: String, first: String, second: String) -> Dictionary:
	return Bridge.reconstruct(world,actor,first,second)
static func definition() -> Dictionary: return Evidence.make_definition(ID,"I03/I04/I07")
