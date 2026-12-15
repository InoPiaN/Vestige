extends SceneTree
const Motion=preload("res://art/dark_pixel/animation/visual_state.gd")
const Sockets=preload("res://art/dark_pixel/animation/weapon_sockets.gd")
const Art=preload("res://art/dark_pixel/animation/character_art.gd")
var failed:=0
func check(ok: bool,label: String) -> void:
	if ok: print("PASS: ",label)
	else:
		failed+=1
		push_error(label)
func _initialize() -> void:
	for direction in Motion.DIRECTIONS:
		for distance in [0.0,0.1,0.5,1.75,10.0,1000.0]:
			var p: Dictionary={"motion":0.12,"steps":distance*2.5,"direction":direction}
			check(Motion.choose(p,0,false).frame==Motion.choose(p,0,true).frame,"walk/run share distance phase "+direction+str(distance))
		var stopped: Dictionary={"motion":0.0,"steps":123.45,"direction":direction}
		check(Motion.choose(stopped,0).state=="idle","stop returns neutral stance "+direction)
		var melee: Dictionary=Motion.choose({"attack":0.5,"direction":direction},0)
		var rect: Rect2=Motion.region(melee.state,direction,melee.frame)
		check(not Art.LAYERS.effect.get_image().get_region(Rect2i(rect)).get_used_rect().size==Vector2i.ZERO,"legacy first melee frame contains hit effect "+direction)
		check(not Art.texture_for("effect",rect).get_image().get_region(Rect2i(rect)).get_used_rect().size==Vector2i.ZERO,"active first melee frame contains hit effect "+direction)
		var bow: Dictionary={"attack":0.7,"shot_time":0.2,"equipment":{"weapon":"shortbow"}}
		check(Motion.choose(bow,0).frame==5,"release starts with projectile "+direction)
		bow.shot_time=0.01
		check(Motion.choose(bow,0).frame==7,"release progresses before projectile expires "+direction)
		bow.shot_time=0.0
		bow.attack=0.5
		check(Motion.choose(bow,0).frame==7,"projectile expiry never rewinds release "+direction)
	var tracker:=Motion.new()
	var moving: Dictionary={"life":"fixture","motion":0.12,"steps":0.0}
	tracker.observe(moving,0)
	tracker.observe(moving,0.3)
	check(tracker.observe(moving,0.6).state=="walk","unchanged speed keeps walking by default")
	check(Sockets.SWORD.size()==224,"every preserved slot has a sword attachment")
	var all_inside:=true
	for point in Sockets.SWORD:
		all_inside=all_inside and point[0]>=0 and point[0]<72 and point[1]>=0 and point[1]<72
	check(all_inside,"weapon attachment coordinates remain in source cells")
	quit(1 if failed else 0)
