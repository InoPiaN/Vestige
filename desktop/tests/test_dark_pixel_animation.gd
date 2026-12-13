extends SceneTree
# Run after Godot 4.5.1 import: godot --headless --path desktop --script res://tests/test_dark_pixel_animation.gd
const Motion = preload("res://art/dark_pixel/animation/visual_state.gd")
const Art = preload("res://art/dark_pixel/animation/character_art.gd")
const NPC = preload("res://art/placeholders/chapter1_character_art.gd")
var failures: Array[String] = []

func check(ok: bool, label: String) -> void:
	if not ok:
		failures.append(label)

func _initialize() -> void:
	var cells: Dictionary = {}
	for state in Motion.ROWS:
		var span: Vector2i = Motion.ROWS[state]
		for direction in Motion.DIRECTIONS:
			for frame in range(span.y):
				var r: Rect2 = Motion.region(state,direction,frame)
				check(r.size==Vector2(72,72) and r.position.x>=0 and r.position.y>=0 and r.end.x<=288 and r.end.y<=4032,"atlas bounds "+state)
				check(not cells.has(r.position),"duplicate atlas address")
				cells[r.position]=true
	check(cells.size()==224,"224 addressable cells")
	for key in Art.LAYERS:
		var tex: Texture2D = Art.LAYERS[key]
		check(tex!=null and tex.get_size()==Vector2(288,4032),"texture dimensions "+key)
	var examples: Array = [
		[{"alive":true},"idle"],[{"motion":0.12,"steps":1},"walk"],
		[{"attack":0.5,"action":"attack","equipment":{"weapon":"iron_sword"}},"melee"],
		[{"attack":0.7,"action":"attack","equipment":{"weapon":"shortbow"}},"ranged"],
		[{"attack":0.5,"guard_time":2.0},"guard"],[{"guard_time":0.8},"guard"],
		[{"attack":0.3,"guard_time":0.8},"melee"],
		[{"dodge":0.4,"attack":0.5},"dodge"],[{"hurt":0.22,"attack":0.5},"hit"],
		[{"attack":0.4,"action":"work"},"idle"]
	]
	for e in examples:
		check(Motion.choose(e[0],0.0).state==e[1],"state "+String(e[1]))
	check(Motion.choose({"motion":0.12},0.0,true).state=="run","visual run")
	check(Motion.choose({"attack":0.5},0.0).frame==2,"immediate attack starts on contact pose")
	check(Motion.choose({"attack":0.001},0.0).frame==7,"attack last")
	check(Motion.choose({"alive":false},0.0,false,0.0).visible,"witnessed death starts")
	check(not Motion.choose({"alive":false},0.0).visible,"preexisting dead hidden")
	check(not Motion.choose({"alive":false},0.0,false,0.6).visible,"death expires")
	var tracker := Motion.new()
	tracker.sustained_run_preview=true
	var a := {"life":"qa-life-a","alive":true,"motion":0.12}
	check(tracker.observe(a,0.0).state=="walk","walk starts")
	tracker.observe(a,0.3)
	check(tracker.observe(a,0.6).state=="run","continuous motion visual run")
	a.motion=0.0
	check(tracker.observe(a,0.65).state=="idle","motion stops")
	a.alive=false
	check(tracker.observe(a,0.7).visible,"observed death")
	check(tracker.observe(a,0.95).frame>0,"death advances")
	tracker.observe(a,1.15)
	check(not tracker.observe(a,1.35).visible,"death finishes")
	check(not tracker.observe({"life":"old-death","alive":false},1.4).visible,"old death remains hidden")
	check(NPC.WALK.get_size()==Vector2(128,1664),"NPC walk dimensions")
	for id in ["bran","sera","kael"]:
		for dir in NPC.DIRECTION_COLUMNS:
			for i in range(8):
				var t: Texture2D = NPC.walking_sprite_for(id,dir,i)
				check(t!=null and t.get_size()==Vector2(32,52),"NPC walking frame")
	check(NPC.walking_sprite_for("iren","down",0)==null,"Iren remains unbound")
	print("Dark pixel full-animation failures: ",failures)
	quit(0 if failures.is_empty() else 1)
