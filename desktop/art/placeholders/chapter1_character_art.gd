extends RefCounted
## D-style art. The fourth atlas column is Iren, reserved for author reference.
const ATLAS = preload("res://art/dark_pixel/characters_atlas.png")
const IDS := {"bran":0,"sera":1,"kael":2}
static var _sprites: Dictionary = {}
static var _portraits: Dictionary = {}

static func sprite_for(key: String) -> Texture2D:
	if not IDS.has(key):
		return null
	if not _sprites.has(key):
		var texture := AtlasTexture.new()
		texture.atlas=ATLAS
		texture.region=Rect2(int(IDS[key])*32,64,32,52)
		texture.filter_clip=true
		_sprites[key]=texture
	return _sprites[key]

static func draw_sprite(canvas: Node2D, key: String, x: float, y: float) -> bool:
	var texture := sprite_for(key)
	if texture == null:
		return false
	canvas.draw_texture_rect(texture,Rect2(Vector2(roundf(x)-8,roundf(y)-17.5),Vector2(16,26)),false)
	return true

static func portrait_for(key: String) -> Texture2D:
	if not IDS.has(key):
		return null
	if not _portraits.has(key):
		var texture := AtlasTexture.new()
		texture.atlas=ATLAS
		texture.region=Rect2(int(IDS[key])*64,0,64,64)
		texture.filter_clip=true
		_portraits[key]=texture
	return _portraits[key]
