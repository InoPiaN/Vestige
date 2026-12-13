extends SceneTree
# Run after Godot editor import.
const Art = preload("res://art/placeholders/chapter1_character_art.gd")
const VillageEnvironment = preload("res://art/placeholders/ash_village_art.gd")
const PlayerArt = preload("res://art/dark_pixel/player_layer_art.gd")
func _initialize() -> void:
	var failures: Array[String] = []
	for key in ["bran","sera","kael"]:
		for direction in ["down","left","up","right"]:
			var sprite: Texture2D = Art.sprite_for(key,direction)
			if sprite == null or sprite.get_size() != Vector2(32,52):
				failures.append(key+" "+direction+" sprite size")
			else:
				var region: Rect2=(sprite as AtlasTexture).region
				if region.position != Vector2(Art.DIRECTION_COLUMNS[direction]*32,Art.IDS[key]*52):
					failures.append(key+" "+direction+" wrong region")
		var face: Texture2D = Art.portrait_for(key)
		if face == null or face.get_size() != Vector2(64,64):
			failures.append(key+" portrait size")
	for key in ["iren","","unknown"]:
		if Art.sprite_for(key)!=null or Art.portrait_for(key)!=null:
			failures.append(key+" must not bind to public runtime")
	var env := VillageEnvironment.new()
	env.load_assets()
	for key in VillageEnvironment.ASSETS:
		var tex: Texture2D = env.textures.get(key)
		if tex == null:
			failures.append(key+" missing environment texture")
		elif key!="entry_marker":
			var atlas_texture := tex as AtlasTexture
			if atlas_texture==null or atlas_texture.region.end.x>VillageEnvironment.ATLAS.get_width() or atlas_texture.region.end.y>VillageEnvironment.ATLAS.get_height():
				failures.append(key+" invalid atlas region")
	if Art.DIRECTIONS.get_size()!=Vector2(128,208) or PlayerArt.CLOTH.get_size()!=Vector2(128,52) or PlayerArt.WALK.get_size()!=Vector2(128,208):
		failures.append("directional atlas dimensions")
	for direction in ["down","left","up","right"]:
		for frame in range(4):
			var region := PlayerArt.walk_region(direction,frame)
			if region.size!=Vector2(32,52) or region.end.x>128 or region.end.y>208:
				failures.append("player region out of bounds")
			if PlayerArt.frame_for({"motion":1.0,"steps":frame})!=frame:
				failures.append("player frame selection")
	if PlayerArt.frame_for({"motion":0.0,"steps":3})!=0:
		failures.append("idle frame selection")
	if PlayerArt.column_for("left")!=PlayerArt.column_for("right"):
		failures.append("left mirror contract")
	if Art.sprite_for("iren","up")!=null or Art.sprite_for("bran","invalid")!=Art.sprite_for("bran","down"):
		failures.append("NPC directional fallback")
	print("Chapter1 D-style art failures: ",failures)
	quit(0 if failures.is_empty() else 1)
