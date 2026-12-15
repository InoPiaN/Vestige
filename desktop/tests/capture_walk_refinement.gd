extends "res://tests/capture_walk_remaster.gd"
## Separate evidence for 02B; compare with the exact archived 02 renderer.
const PreviousWalk=preload("res://tests/fixtures/qa_walk_002_character_art.gd")
class RefinedComparison extends Node2D:
	var entries: Array=[]
	func _draw() -> void:
		for e in entries:
			var at: Vector2=e.at
			draw_string(ThemeDB.fallback_font,at+Vector2(-32,-34),e.label,HORIZONTAL_ALIGNMENT_LEFT,-1,10,Color.WHITE)
			if e.get("legacy",false):
				PreviousWalk.draw_person(self,e.person,e.visual,e.clock,at.x,at.y)
			else:
				Art.draw_person(self,e.person,e.visual,e.clock,at.x,at.y)

func capture_extra(vp: SubViewport) -> void:
	for child in vp.get_children(): child.queue_free()
	await process_frame
	var canvas := RefinedComparison.new()
	canvas.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	vp.add_child(canvas)
	for d in KEYS:
		for f in range(8):
			for row in range(2):
				var y: int = 48 + (2 * Motion.DIRECTIONS[d] + row) * 58
				var e := entry(person(),"walk",d,f,("%s %s %d" % ["old" if row == 0 else "new",d,f]),Vector2(40+78*f,y))
				e.legacy = row == 0
				e.clock = f / 16.0
				canvas.entries.append(e)
	canvas.queue_redraw()
	await save_view(vp,"walk-comparison")
	for d in KEYS:
		for subframe in range(4):
			canvas.entries.clear()
			for row in range(OUTFITS.size()):
				var p := person()
				match row:
					0: p.equipment.weapon = "none"
					2: p.equipment.weapon = "shortbow"
					3: p.gear_quality.sword.upgrade = 3
					4: p.equipment.body = "leather"
					5,6,7:
						p.equipment.body = "iron_armor"
						if row >= 6:
							p.equipment.head = "hood"
							p.equipment.cloak = "traveler"
							p.hide_helmet = row == 7
				p.gear_instances.armor = p.equipment.body
				for f in range(8):
					var e := entry(p,"walk",d,f,OUTFITS[row]+" "+str(f),Vector2(40+78*f,48+58*row))
					e.visual["walk_subframe"]=subframe
					e.clock = f / 16.0
					canvas.entries.append(e)
			canvas.queue_redraw()
			await save_view(vp,"gear-walk-%s-%d" % [d,subframe])
	# Compare against the actual 002-02 runtime, including its unchanged idle.
	for f in range(60):
		canvas.entries.clear()
		for d in KEYS:
			for old in [true,false]:
				var p := person()
				p.direction = d
				if f >= 20 and f < 40:
					p.motion = 0.12
					p.steps = (f-20)*0.05*3.2*2.5
				var e := entry(p,"idle",d,0,("old " if old else "new ")+d,Vector2(85+Motion.DIRECTIONS[d]*145,140 if old else 250))
				e.visual = Motion.choose(p,f*0.05)
				e.clock = f*0.05
				e.legacy = old
				canvas.entries.append(e)
		canvas.queue_redraw()
		await save_view(vp,"motion/transition-%02d" % f)
	vp.queue_free()
	await process_frame
	await village_motion()

func village_motion() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.save_path = Paths.path("walk-validation.json")
	game.start_single()
	# This temporary instance only samples movement. Keep shortcut-driven
	# dialogs out of the capture, without bypassing input polling or physics.
	game.set_process_unhandled_key_input(false)
	live_view = game.view
	game.view.set_process(false)
	var p: Dictionary = game.world.people.local
	var trace := []
	var clock := 0.0
	for d in KEYS:
		# Keep the sole clear of the inspection prompt drawn over the actor at x=16.
		p.x = 18.5
		p.y = 10.0
		p.steps = 0.0
		p.motion = 0.0
		var start := Vector2(p.x,p.y)
		# Start half a tick in. A whole tick would put every fourth sample
		# exactly at a floating-point slot boundary after the physics step.
		for tick in range(65):
			key_event(d,true)
			var dt := 1.0/128 if tick == 0 else 1.0/64
			game._physics_process(dt)
			clock += dt
			game.view.clock = clock
			var pose: Dictionary = game.view.visual_motion.observe(p,clock)
			check(pose.state=="walk" and pose.direction==d and pose.frame==floori(tick/4.0)%8,"phase %s %d" % [d,tick])
			check(pose.walk_subframe==tick%4,"subphase %s %d" % [d,tick])
			trace.append({"direction":d,"tick":tick,"x":p.x,"y":p.y,"frame":pose.frame,"subframe":pose.walk_subframe,"steps":p.steps})
			await save_view(game.view.get_viewport(),"motion/ground-%s-%03d" % [d,tick])
		key_event(d,false)
		check(absf(start.distance_to(Vector2(p.x,p.y))-3.2*64.5/64)<0.001,"unobstructed "+d)
	p.x = 13.0
	p.y = 10.0
	p.steps = 0.0
	var i := 0
	for d in ["right","down","left","up"]:
		for tick in range(17):
			key_event(d,true)
			var steps: float = p.steps
			game._physics_process(1.0/32)
			clock += 1.0/32
			game.view.clock = clock
			var pose: Dictionary = game.view.visual_motion.observe(p,clock)
			check(pose.direction==d and pose.state=="walk" and absf(p.steps-steps-0.25)<0.0001,"turn %d" % i)
			check(4*pose.frame+pose.walk_subframe==posmod(floori(p.steps*8.0),32),"turn phase %d" % i)
			await save_view(game.view.get_viewport(),"motion/turn-%02d" % i)
			if i==8: await save_view(root,"village-walking")
			i += 1
		key_event(d,false)
	for tick in range(12):
		game._physics_process(1.0/32)
		clock += 1.0/32
		game.view.clock = clock
		await save_view(game.view.get_viewport(),"motion/turn-%02d" % i)
		i += 1
	check(Motion.choose(p,clock).state=="idle","settled after turn")
	var file := FileAccess.open(output.path_join("ground.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(trace,"\t"))
	file.close()
	game.mode = "menu"
	game.queue_free()
	await process_frame
