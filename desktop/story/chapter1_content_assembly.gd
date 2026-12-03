extends RefCounted
## Explicit composition only; no runtime scanning or dynamic resource loading.
const Diary = preload("res://story/chapter1_diary_content.gd")
static func definitions() -> Array: return [Diary.definition()]
static func adapters() -> Dictionary: return {Diary.ID:Diary.new()}
static func targets() -> Array: return [Diary.target_definition()]
