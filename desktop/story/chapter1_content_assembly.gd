extends RefCounted
## Explicit approved content list; adding a legacy evidence row needs no Core or main edits.
const Evidence = preload("res://story/chapter1_evidence_content.gd")
const Dialogue = preload("res://story/chapter1_dialogue_content.gd")
const Inference = preload("res://story/chapter1_inference_content.gd")
const CONTENT := [
	{"owner":"chapter1.diary","target":"last_promise","logical":"E01"},
	{"owner":"chapter1.chapel","target":"chapel_traces","logical":"E05"},
	{"owner":"chapter1.token","target":"kael_token","logical":"E06"},
	{"owner":"chapter1.device_log","target":"device_log","logical":"E07"},
	{"owner":"chapter1.tool","target":"device_key","logical":"E13"}
]
static func definitions() -> Array:
	var result: Array = [Dialogue.definition(),Inference.definition()]
	for item in CONTENT: result.append(Evidence.make_definition(item.owner,item.logical))
	return result
static func adapters() -> Dictionary:
	var result := {Dialogue.ID:Dialogue.new(),Inference.ID:Inference.new()}
	result[Dialogue.ID].review_content = result[Inference.ID]
	for item in CONTENT: result[item.owner] = Evidence.new(item.owner,item.target)
	return result
static func targets() -> Array:
	var result: Array = []
	for item in CONTENT: result.append(Evidence.make_target(item.owner,item.target))
	return result
