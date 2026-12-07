extends RefCounted
## Explicit content assembly. No approved main-story gameplay bindings yet.
static func entries() -> Array:
	return [{"definition":preload("res://story/main_story_catalog.gd").definition(),"routes":[],"presentation":{}}]
