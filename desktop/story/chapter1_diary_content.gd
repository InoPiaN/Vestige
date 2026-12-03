extends "res://story/chapter1_evidence_content.gd"
## Existing E01 public adapter entry kept for callers and fixtures.
const ID := "chapter1.diary"
const TARGET := "last_promise"
func _init() -> void: super(ID,TARGET)
static func definition() -> Dictionary: return make_definition(ID,"E01")
static func target_definition() -> Dictionary: return make_target(ID,TARGET)
