extends RefCounted
## Full 72x72 raster layer stack; shared region per pose, original world footprint.
const Rules = preload("res://world.gd")
const Sockets = preload("res://art/dark_pixel/animation/weapon_sockets.gd")
const Motion = preload("res://art/dark_pixel/animation/visual_state.gd")
const LAYERS := {
	"base": preload("res://art/dark_pixel/animation/base.png"),
	"cloth": preload("res://art/dark_pixel/animation/cloth.png"),
	"skin": preload("res://art/dark_pixel/animation/skin.png"),
	"hair0": preload("res://art/dark_pixel/animation/hair0.png"),
	"hair1": preload("res://art/dark_pixel/animation/hair1.png"),
	"hair2": preload("res://art/dark_pixel/animation/hair2.png"),
	"cloak": preload("res://art/dark_pixel/animation/cloak.png"),
	"hood": preload("res://art/dark_pixel/animation/hood.png"),
	"leather": preload("res://art/dark_pixel/animation/leather.png"),
	"iron": preload("res://art/dark_pixel/animation/iron.png"),
	"sword": preload("res://art/dark_pixel/animation/sword.png"),
	"bow": preload("res://art/dark_pixel/animation/bow.png"),
	"effect": preload("res://art/dark_pixel/animation/effect.png")
}
## ART-CHAR-002 stage 1: override only the four idle rows. The validated 224-slot atlases remain intact.
const IDLE_LAYERS := {
	"base": preload("res://art/dark_pixel/animation/idle_remaster/base.png"),
	"cloth": preload("res://art/dark_pixel/animation/idle_remaster/cloth.png"),
	"skin": preload("res://art/dark_pixel/animation/idle_remaster/skin.png"),
	"hair0": preload("res://art/dark_pixel/animation/idle_remaster/hair0.png"),
	"hair1": preload("res://art/dark_pixel/animation/idle_remaster/hair1.png"),
	"hair2": preload("res://art/dark_pixel/animation/idle_remaster/hair2.png"),
	"cloak": preload("res://art/dark_pixel/animation/idle_remaster/cloak.png"),
	"hood": preload("res://art/dark_pixel/animation/idle_remaster/hood.png"),
	"leather": preload("res://art/dark_pixel/animation/idle_remaster/leather.png"),
	"iron": preload("res://art/dark_pixel/animation/idle_remaster/iron.png")
}
## ART-CHAR-002-02B: four presentation subposes per legacy walk slot, x groups 0..3.
const WalkSockets = preload("res://art/dark_pixel/animation/walk_refinement/walk_sockets.gd")
const WALK_LAYERS := {
	"base": preload("res://art/dark_pixel/animation/walk_refinement/base.png"),
	"bow": preload("res://art/dark_pixel/animation/walk_refinement/bow.png"),
	"cloak": preload("res://art/dark_pixel/animation/walk_refinement/cloak.png"),
	"cloth": preload("res://art/dark_pixel/animation/walk_refinement/cloth.png"),
	"hair0": preload("res://art/dark_pixel/animation/walk_refinement/hair0.png"),
	"hair1": preload("res://art/dark_pixel/animation/walk_refinement/hair1.png"),
	"hair2": preload("res://art/dark_pixel/animation/walk_refinement/hair2.png"),
	"hood": preload("res://art/dark_pixel/animation/walk_refinement/hood.png"),
	"iron": preload("res://art/dark_pixel/animation/walk_refinement/iron.png"),
	"leather": preload("res://art/dark_pixel/animation/walk_refinement/leather.png"),
	"skin": preload("res://art/dark_pixel/animation/walk_refinement/skin.png"),
	"sword": preload("res://art/dark_pixel/animation/walk_refinement/sword.png")
}
## ART-CHAR-002-03: melee-only override, original global rows 20..27.
const MeleeSockets = preload("res://art/dark_pixel/animation/melee_remaster/melee_sockets.gd")
const MELEE_LAYERS := {
	"base": preload("res://art/dark_pixel/animation/melee_remaster/base.png"),
	"cloak": preload("res://art/dark_pixel/animation/melee_remaster/cloak.png"),
	"cloth": preload("res://art/dark_pixel/animation/melee_remaster/cloth.png"),
	"effect": preload("res://art/dark_pixel/animation/melee_remaster/effect.png"),
	"hair0": preload("res://art/dark_pixel/animation/melee_remaster/hair0.png"),
	"hair1": preload("res://art/dark_pixel/animation/melee_remaster/hair1.png"),
	"hair2": preload("res://art/dark_pixel/animation/melee_remaster/hair2.png"),
	"hood": preload("res://art/dark_pixel/animation/melee_remaster/hood.png"),
	"iron": preload("res://art/dark_pixel/animation/melee_remaster/iron.png"),
	"leather": preload("res://art/dark_pixel/animation/melee_remaster/leather.png"),
	"skin": preload("res://art/dark_pixel/animation/melee_remaster/skin.png"),
	"sword": preload("res://art/dark_pixel/animation/melee_remaster/sword.png")
}
const SKINS := [Color("e0b78a"),Color("b88963"),Color("805c49")]
const HAIRS := [Color("927348"),Color("c3a56c"),Color("b27060"),Color("c4c8c0")]
const CLOTHS := [Color("a36c52"),Color("637e9b"),Color("63877b"),Color("967fa0")]

static func texture_for(key: String, src: Rect2) -> Texture2D:
	# Idle rows are exactly 0..3, and keep the same region and body anchor.
	# Idle retains its validated weapon textures; walk has its own grips and weapon images.
	if src.position.y>=0.0 and src.end.y<=288.0 and IDLE_LAYERS.has(key):
		return IDLE_LAYERS[key]
	if src.position.y>=288.0 and src.end.y<=864.0 and WALK_LAYERS.has(key):
		return WALK_LAYERS[key]
	if src.position.y>=1440.0 and src.end.y<=2016.0 and MELEE_LAYERS.has(key):
		return MELEE_LAYERS[key]
	return LAYERS.get(key)

static func render_source(visual: Dictionary) -> Rect2:
	var src: Rect2 = Motion.region(String(visual.state),String(visual.direction),int(visual.frame))
	if visual.state=="walk":
		src.position.x+=288*clampi(int(visual.get("walk_subframe",0)),0,3)
	return src

static func sword_socket_for(src: Rect2) -> Vector2:
	var index: int = int(src.position.y/72)*4+int(src.position.x/72)
	if src.position.y>=288.0 and src.end.y<=864.0:
		var col: int = posmod(int(src.position.x/72),4)
		var subframe: int = int(src.position.x/288)
		var frame: int = int(src.position.y/72)-4
		return WalkSockets.SWORD[(frame*4+subframe)*4+col]
	if src.position.y>=1440.0 and src.end.y<=2016.0:
		return MeleeSockets.SWORD[index-80]
	var socket: Array = Sockets.SWORD[index]
	return Vector2(socket[0],socket[1])

static func layer(canvas: CanvasItem, key: String, dst: Rect2, src: Rect2, tint: Color=Color.WHITE) -> void:
	var tex: Texture2D = texture_for(key,src)
	canvas.draw_texture_rect_region(tex,dst,src,tint,false,true)

static func tint_for(color: Color, state: String) -> Color:
	if state=="hit":
		return color.lerp(Color("f0d7b3"),0.48)
	if state=="dodge":
		return color.lerp(Color("b7d8d5"),0.23)
	return color

static func grade_for(p: Dictionary, slot: String, kind: String) -> int:
	var id: String = String(p.get("equipped_ids",{}).get(slot,""))
	if id.is_empty():
		return 0
	if slot=="body" and p.get("gear_instances",{}).get(id,"")!=kind:
		return 0
	return clampi(int(p.get("gear_quality",{}).get(id,{}).get("upgrade",0)),0,3)

static func grade_tint(grade: int) -> Color:
	return [Color.WHITE,Color("d9e8d9"),Color("9dd5dd"),Color("7cd8e4")][clampi(grade,0,3)]

static func draw_person(canvas: CanvasItem, p: Dictionary, visual: Dictionary, clock: float, x: float, y: float) -> void:
	if not visual.get("visible",false):
		return
	var state: String = visual.state
	var direction: String = visual.direction
	var src: Rect2 = render_source(visual)
	var dst := Rect2(Vector2(roundf(x)-18.0,roundf(y)-20.5),Vector2(36,36))
	var look: Dictionary = Rules.clean_look(p.get("look",{}))
	var gear: Dictionary = p.get("equipment",{})
	var skin: Color = SKINS[clampi(int(look.skin),0,SKINS.size()-1)]
	var hair: Color = HAIRS[clampi(int(look.hair_color),0,HAIRS.size()-1)]
	var cloth: Color = CLOTHS[clampi(int(look.cloth),0,CLOTHS.size()-1)]
	var cloak: bool = gear.get("cloak","none")=="traveler"
	var back: bool = direction=="up"
	var body: String = gear.get("body","none")
	var weapon: String = gear.get("weapon","none")
	var plain: Color = tint_for(Color.WHITE,state)
	if cloak and not back:
		layer(canvas,"cloak",dst,src,plain)
	layer(canvas,"base",dst,src,plain)
	layer(canvas,"cloth",dst,src,tint_for(cloth,state))
	layer(canvas,"skin",dst,src,tint_for(skin,state))
	layer(canvas,"hair"+str(clampi(int(look.hair),0,2)),dst,src,tint_for(hair,state))
	var armor_grade: int = grade_for(p,"body",body) if body in ["leather","iron_armor"] else 0
	if body in ["leather","iron_armor"]:
		var armor_key: String = "iron" if body=="iron_armor" else "leather"
		# A back-facing cloak suppresses upgrade tint even at animated edge pixels.
		var visible_grade: int = 0 if back and cloak else armor_grade
		layer(canvas,armor_key,dst,src,tint_for(grade_tint(visible_grade),state))
	if cloak and back:
		layer(canvas,"cloak",dst,src,plain)
	if gear.get("head","none")=="hood" and not p.get("hide_helmet",false):
		layer(canvas,"hood",dst,src,plain)
	var sword_grade: int = grade_for(p,"weapon",weapon) if weapon=="iron_sword" else 0
	if weapon=="iron_sword":
		layer(canvas,"sword",dst,src,tint_for(grade_tint(sword_grade),state))
	elif weapon=="shortbow":
		layer(canvas,"bow",dst,src,plain)
	if state in ["guard","dodge","hit"] or (state=="melee" and weapon=="iron_sword"):
		layer(canvas,"effect",dst,src)
	# Dynamic enhancement sparkle remains visual, never a combat/stat change.
	# Occluded back armour and unequipped items must not leave glow.
	if state!="death":
		if armor_grade==3 and not (back and cloak):
			spark(canvas,Vector2(x-2,y-5),clock,0.6,Color("b7dedb"))
		if sword_grade==3:
			spark(canvas,dst.position+sword_socket_for(src)*0.5,clock,1.0,Color("b4e4eb"))

static func spark(canvas: CanvasItem, center: Vector2, clock: float, rate: float, color: Color) -> void:
	# Complete the 3-column / 4-row path before repeating (LCM = 12).
	# An 8-frame reset jumps early and aliases the one-second idle comparison.
	var frame: int = posmod(floori(clock*8.0*rate),12)
	var at := (center+Vector2(float(frame%3)-1.0,-float(frame%4))).round()
	canvas.draw_rect(Rect2(at,Vector2(1,1)),color)
