extends RefCounted
## Only existing public NPC IDs are mapped; Iren remains unbound author reference.
const SPRITES := {
	"bran": preload("res://art/placeholders/chapter1_characters/bran_sprite.svg"),
	"sera": preload("res://art/placeholders/chapter1_characters/sera_sprite.svg"),
	"kael": preload("res://art/placeholders/chapter1_characters/kael_sprite.svg")
}
const PORTRAITS := {
	"bran": preload("res://art/placeholders/chapter1_characters/bran_portrait.svg"),
	"sera": preload("res://art/placeholders/chapter1_characters/sera_portrait.svg"),
	"kael": preload("res://art/placeholders/chapter1_characters/kael_portrait.svg")
}

static func draw_sprite(canvas: Node2D, key: String, x: float, y: float) -> bool:
	var texture: Texture2D = SPRITES.get(key)
	if texture == null:
		return false
	canvas.draw_texture_rect(texture,Rect2(Vector2(roundf(x)-8,roundf(y)-17.5),Vector2(16,26)),false)
	return true

static func portrait_for(key: String) -> Texture2D:
	return PORTRAITS.get(key)
