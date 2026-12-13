extends SceneTree
# Run after Godot editor import.
const Art = preload("res://art/placeholders/chapter1_character_art.gd")
const Environment = preload("res://art/placeholders/ash_village_art.gd")
func _initialize() -> void:
	var failures: Array[String] = []
	for key in ["bran","sera","kael"]:
		var sprite: Texture2D = Art.sprite_for(key)
		var face: Texture2D = Art.portrait_for(key)
		if sprite == null or sprite.get_size() != Vector2(32,52):
			failures.append(key+" sprite size")
		if face == null or face.get_size() != Vector2(64,64):
			failures.append(key+" portrait size")
	for key in ["iren","","unknown"]:
		if Art.sprite_for(key)!=null or Art.portrait_for(key)!=null:
			failures.append(key+" must not bind to public runtime")
	var env := Environment.new()
	env.load_assets()
	for key in Environment.ASSETS:
		var tex: Texture2D = env.textures.get(key)
		if tex == null:
			failures.append(key+" missing environment texture")
		elif key!="entry_marker":
			var atlas_texture := tex as AtlasTexture
			if atlas_texture==null or atlas_texture.region.end.x>Environment.ATLAS.get_width() or atlas_texture.region.end.y>Environment.ATLAS.get_height():
				failures.append(key+" invalid atlas region")
	print("Chapter1 D-style art failures: ",failures)
	quit(0 if failures.is_empty() else 1)
