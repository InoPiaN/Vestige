extends RefCounted
## D-style art. The fourth atlas column is Iren, reserved for author reference.
const ATLAS = preload("res://art/dark_pixel/characters_atlas.png")
const DIRECTIONS = preload("res://art/dark_pixel/npc_directions.png")
const WALK = preload("res://art/dark_pixel/animation/npc_walk.png")
const DIRECTION_COLUMNS := {"down":0,"left":1,"up":2,"right":3}
const IDS := {"bran":0,"sera":1,"kael":2}
static var _sprites: Dictionary = {}
static var _portraits: Dictionary = {}

static func sprite_for(key: String, direction: String="down") -> Texture2D:
	if not IDS.has(key):
		return null
	var col := int(DIRECTION_COLUMNS.get(direction,0))
	var cache_key := key+":"+str(col)
	if not _sprites.has(cache_key):
		var texture := AtlasTexture.new()
		texture.atlas=DIRECTIONS
		texture.region=Rect2(col*32,int(IDS[key])*52,32,52)
		texture.filter_clip=true
		_sprites[cache_key]=texture
	return _sprites[cache_key]

static func walking_sprite_for(key: String, direction: String, frame: int) -> Texture2D:
	if not IDS.has(key):
		return null
	var col: int = DIRECTION_COLUMNS.get(direction,0)
	var f: int = posmod(frame,8)
	var cache_key: String = key+":walk:"+str(col)+":"+str(f)
	if not _sprites.has(cache_key):
		var texture := AtlasTexture.new()
		texture.atlas=WALK
		texture.region=Rect2(col*32,(int(IDS[key])*8+f)*52,32,52)
		texture.filter_clip=true
		_sprites[cache_key]=texture
	return _sprites[cache_key]

static func draw_sprite(canvas: Node2D, key: String, x: float, y: float, direction: String="down", person: Dictionary={}) -> bool:
	var moving: bool = float(person.get("motion",0.0))>0.0
	var texture: Texture2D = walking_sprite_for(key,direction,floori(float(person.get("steps",0.0))*2.0)) if moving else sprite_for(key,direction)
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
