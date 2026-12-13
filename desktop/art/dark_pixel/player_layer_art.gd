extends RefCounted
## D-style modular player layers. Kept in the original 32x52 painter coordinates.
const CLOTH = preload("res://art/dark_pixel/player_cloth.png")
const WALK = preload("res://art/dark_pixel/player_walk.png")
const CELL := Vector2(32,52)
const COLUMNS := {"down":0,"left":1,"up":2,"right":3}

static func column_for(direction: String) -> int:
	# PixelWorld mirrors the left-facing painter, so select the canonical right-facing layer.
	if direction=="left":
		return 3
	return int(COLUMNS.get(direction,0))

static func frame_for(person: Dictionary) -> int:
	if float(person.get("motion",0.0))<=0.0:
		return 0
	return posmod(int(person.get("steps",0)),4)

static func cloth_region(direction: String) -> Rect2:
	return Rect2(Vector2(column_for(direction)*32,0),CELL)

static func walk_region(direction: String, frame: int) -> Rect2:
	return Rect2(Vector2(column_for(direction)*32,clampi(frame,0,3)*52),CELL)

static func draw_cloth(canvas: CanvasItem, pose: Dictionary, color: Color) -> void:
	var tint := color
	if pose.get("hurt",false):
		tint=tint.lerp(Color("f0d7b3"),0.65)
	elif pose.get("dodging",false):
		tint=tint.lerp(Color("b7d8d5"),0.35)
	canvas.draw_texture_rect_region(CLOTH,Rect2(Vector2.ZERO,CELL),cloth_region(String(pose.get("direction","down"))),tint)

static func draw_boots(canvas: CanvasItem, pose: Dictionary, frame: int) -> void:
	var tint := Color.WHITE
	if pose.get("hurt",false):
		tint=Color(1.35,1.30,1.20)
	elif pose.get("dodging",false):
		tint=Color(1.08,1.23,1.24)
	canvas.draw_texture_rect_region(WALK,Rect2(Vector2.ZERO,CELL),walk_region(String(pose.get("direction","down")),frame),tint)
