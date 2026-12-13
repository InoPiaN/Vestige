extends SceneTree
# Run after editor import: godot --headless --path desktop --script res://tests/test_chapter1_placeholder_character_art.gd
const Art = preload("res://art/placeholders/chapter1_character_art.gd")
func _initialize() -> void:
	var failures: Array[String] = []
	for key in ["bran","sera","kael"]:
		var sprite: Texture2D = Art.SPRITES.get(key)
		var face: Texture2D = Art.portrait_for(key)
		if sprite == null or sprite.get_size() != Vector2(32,52):
			failures.append(key+" sprite size")
		if face == null or face.get_size() != Vector2(96,96):
			failures.append(key+" portrait size")
	for key in ["iren","","unknown"]:
		if Art.SPRITES.has(key) or Art.portrait_for(key)!=null:
			failures.append(key+" must not bind to public runtime")
	print("Chapter1 placeholder character art failures: ",failures)
	quit(0 if failures.is_empty() else 1)
