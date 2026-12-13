extends RefCounted
## Temporary presentation art; each source can be replaced independently.
const ASSETS := {
	"tree_ash": {"path":"res://art/placeholders/ash_village/tree_ash.svg", "size":Vector2(26,42), "anchor":Vector2(13,30)},
	"tree_dark": {"path":"res://art/placeholders/ash_village/tree_dark.svg", "size":Vector2(26,42), "anchor":Vector2(13,30)},
	"lantern": {"path":"res://art/placeholders/ash_village/lantern.svg", "size":Vector2(12,32), "anchor":Vector2(6,18)},
	"house": {"path":"res://art/placeholders/ash_village/house.svg", "size":Vector2(68,78), "anchor":Vector2(32,53)},
	"forge": {"path":"res://art/placeholders/ash_village/forge.svg", "size":Vector2(68,78), "anchor":Vector2(32,53)},
	"library": {"path":"res://art/placeholders/ash_village/library.svg", "size":Vector2(68,78), "anchor":Vector2(32,53)},
	"chapel_ruin": {"path":"res://art/placeholders/ash_village/chapel_ruin.svg", "size":Vector2(64,68), "anchor":Vector2(32,45)},
	"entry_marker": {"path":"res://art/placeholders/ash_village/entry_marker.svg", "size":Vector2(14,12), "anchor":Vector2(7,9)}
}
var textures: Dictionary = {}

func load_assets() -> void:
	for key in ASSETS:
		var path: String = ASSETS[key].path
		if ResourceLoader.exists(path):
			var texture := ResourceLoader.load(path) as Texture2D
			if texture != null:
				textures[key] = texture

func draw(canvas: Node2D, key: String, x: float, y: float) -> bool:
	var texture: Texture2D = textures.get(key)
	if texture == null or not ASSETS.has(key):
		return false
	var row: Dictionary = ASSETS[key]
	var anchor: Vector2 = row.anchor
	var size: Vector2 = row.size
	var origin := Vector2(roundf(x),roundf(y)) - anchor
	canvas.draw_texture_rect(texture,Rect2(origin,size),false)
	return true
