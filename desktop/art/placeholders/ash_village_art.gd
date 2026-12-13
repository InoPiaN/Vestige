extends RefCounted
## D-style atlas art; old entry marker is retained until its replacement is ready.
const ATLAS = preload("res://art/dark_pixel/environment_atlas.png")
const ENTRY = preload("res://art/placeholders/ash_village/entry_marker.svg")
# source rectangle, display footprint, world-relative anchor
const ASSETS := {
	"house": {"region":Rect2(0,0,68,78),"size":Vector2(58,66),"anchor":Vector2(29,55)},
	"forge": {"region":Rect2(68,0,68,78),"size":Vector2(64,74),"anchor":Vector2(32,62)},
	"library": {"region":Rect2(136,0,68,78),"size":Vector2(58,66),"anchor":Vector2(29,55)},
	"chapel_ruin": {"region":Rect2(204,0,64,68),"size":Vector2(56,60),"anchor":Vector2(28,46)},
	"tree_ash": {"region":Rect2(0,78,26,42),"size":Vector2(26,42),"anchor":Vector2(13,33)},
	"tree_dark": {"region":Rect2(26,78,26,42),"size":Vector2(26,42),"anchor":Vector2(13,33)},
	"lantern": {"region":Rect2(52,78,12,32),"size":Vector2(12,32),"anchor":Vector2(6,34)},
	"entry_marker": {"size":Vector2(14,12),"anchor":Vector2(7,9)}
}
var textures: Dictionary = {}

func load_assets() -> void:
	textures.clear()
	for key in ASSETS:
		if key=="entry_marker":
			textures[key]=ENTRY
		else:
			var texture := AtlasTexture.new()
			texture.atlas=ATLAS
			texture.region=ASSETS[key].region
			texture.filter_clip=true
			textures[key]=texture

func draw(canvas: Node2D, key: String, x: float, y: float) -> bool:
	var texture: Texture2D = textures.get(key)
	if texture == null or not ASSETS.has(key):
		return false
	var row: Dictionary = ASSETS[key]
	var anchor: Vector2 = row.anchor
	var size: Vector2 = row.size
	var origin := Vector2(roundf(x),roundf(y)) - anchor
	var tint := Color("bdc7cf") if key=="tree_dark" else Color.WHITE
	if key=="lantern":
		canvas.draw_rect(Rect2(roundf(x),roundf(y)-9,2,19),Color("453a30"))
		canvas.draw_rect(Rect2(roundf(x),roundf(y)-7,1,16),Color("78604a"))
	canvas.draw_texture_rect(texture,Rect2(origin,size),false,tint)
	return true
