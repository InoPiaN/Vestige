extends "res://tests/capture_dark_pixel.gd"
## Preserve the exact 02B renderer as a test-only baseline.
const Previous=preload("res://tests/fixtures/qa_02b_character_art.gd")
class Comparison extends Node2D:
	var entries: Array=[]
	var old_only: bool=false
	func _draw() -> void:
		for e in entries:
			var at: Vector2=e.at
			draw_string(ThemeDB.fallback_font,at+Vector2(-30,-32),e.label,HORIZONTAL_ALIGNMENT_LEFT,-1,10,Color.WHITE)
			if old_only or e.get("legacy",false):
				Previous.draw_person(self,e.person,e.visual,e.get("clock",0.0),at.x,at.y)
			else:
				Art.draw_person(self,e.person,e.visual,e.get("clock",0.0),at.x,at.y)

func capture_extra(vp: SubViewport) -> void:
	for child in vp.get_children(): child.queue_free()
	await process_frame
	var canvas:=Comparison.new()
	canvas.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	vp.add_child(canvas)
	for dir in Motion.DIRECTIONS:
		for f in range(8):
			for row in range(2):
				var e:=entry(person(),"melee",dir,f,("old " if row==0 else "new ")+dir+" "+str(f),Vector2(40+78*f,48+58*(2*Motion.DIRECTIONS[dir]+row)))
				e.legacy=row==0
				canvas.entries.append(e)
	canvas.queue_redraw()
	await save_view(vp,"melee-comparison")
	for dir in Motion.DIRECTIONS:
		canvas.entries.clear()
		for row in range(8):
			var p:=person()
			match row:
				0: p.equipment.weapon="none"
				2: p.gear_quality.sword.upgrade=3
				3: p.equipment.body="leather"
				4,5,6,7:
					p.equipment.body="iron_armor"
					if row>=5:
						p.equipment.cloak="traveler"
						p.equipment.head="hood"
						p.hide_helmet=row==7
					if row==6:
						p.gear_quality.sword.upgrade=3
			p.gear_instances.armor=p.equipment.body
			for f in range(8):
				var e:=entry(p,"melee",dir,f,str(row)+" "+str(f),Vector2(40+78*f,48+58*row))
				e.clock=f/16.0
				canvas.entries.append(e)
		canvas.queue_redraw()
		await save_view(vp,"gear-melee-"+dir)
		canvas.entries.clear()
		for row in range(8):
			var q:=person()
			var label: String
			if row<4:
				q.gear_quality.sword.upgrade=row
				label="+"+str(row)
			else:
				label=["skin","hair","hair_color","cloth"][row-4]
				q.look[label]=2 if row<6 else 3
			for f in range(8):
				var e:=entry(q,"melee",dir,f,label,Vector2(40+78*f,48+58*row))
				e.clock=f/16.0
				canvas.entries.append(e)
		canvas.queue_redraw()
		await save_view(vp,"variants-"+dir)
	# Exact pixel comparison of every non-melee basic cell, and all 96 walk intermediate cells.
	# Each pair uses identical positions, labels, equipment and clocks.
	for state in Motion.ROWS:
		if state=="melee":
			continue
		for subframe in range(4 if state=="walk" else 1):
			canvas.entries.clear()
			for dir in Motion.DIRECTIONS:
				var p:=person()
				if state=="ranged":
					p.equipment.weapon="shortbow"
				for f in range(Motion.ROWS[state].y):
					var e:=entry(p,state,dir,f,state+" "+dir+" "+str(f),Vector2(40+78*f,70+100*Motion.DIRECTIONS[dir]))
					e.visual["walk_subframe"]=subframe
					e.clock=f/16.0
					canvas.entries.append(e)
			canvas.old_only=true
			canvas.queue_redraw()
			await process_frame
			await RenderingServer.frame_post_draw
			var before: PackedByteArray=vp.get_texture().get_image().get_data()
			canvas.old_only=false
			canvas.queue_redraw()
			await process_frame
			await RenderingServer.frame_post_draw
			check(before==vp.get_texture().get_image().get_data(),"non-melee RGB preserved "+String(state)+" "+str(subframe))
			if state=="walk" or state=="idle":
				await save_view(vp,"reference-%s-%d" % [state,subframe])
	# Both old and new use the exact same actual attack schedule. Show idle and walking entry separately.
	for mode in ["idle","walk","resume"]:
		for tick in range(30):
			canvas.entries.clear()
			var t: float=tick/40.0
			for dir in Motion.DIRECTIONS:
				for old in [true,false]:
					var p:=person()
					p.direction=dir
					if tick<5 and mode=="walk":
						p.motion=0.12
						p.steps=t*8.0
					elif tick>=5 and tick<25:
						p.attack=0.5-(tick-5)/40.0
					elif mode=="resume" and tick>=25:
						p.motion=0.12
						p.steps=(tick-25)*8.0/40.0
					var e:=entry(p,"idle",dir,0,("old " if old else "new ")+dir,Vector2(85+145*Motion.DIRECTIONS[dir],140 if old else 250))
					e.visual=Motion.choose(p,t)
					e.clock=t
					e.legacy=old
					canvas.entries.append(e)
			canvas.queue_redraw()
			await save_view(vp,"motion/"+mode+"-melee-%02d" % tick)
	vp.queue_free()
	await process_frame
	await capture_contacts()

func capture_contacts() -> void:
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process_unhandled_key_input(false)
	game.save_path=Paths.path("melee-world.json")
	game.start_single()
	live_view=game.view
	game.view.set_process(false)
	var initial: Dictionary=game.world.duplicate(true)
	var trace: Array=[]
	var directions:={"down":Vector2.DOWN,"left":Vector2.LEFT,"up":Vector2.UP,"right":Vector2.RIGHT}
	for weapon in ["iron_sword","none","shortbow"]:
		for dir in directions:
			game.world=initial.duplicate(true)
			var p: Dictionary=game.world.people.local
			var wolf: Dictionary=game.world.wolf
			var offset: Vector2=directions[dir]
			p.x=wolf.x-offset.x
			p.y=wolf.y-offset.y
			p.target_enemy="wolf"
			p.direction="left" if dir=="right" else "right"
			p.sword=1
			p.belongings.shortbow=1
			p.equipment.weapon=weapon
			Rules.Storage.reconcile(p)
			game.view.clock=0.0
			game.refresh()
			var tag: String=weapon+"-"+dir
			var before: int=wolf.hp
			var start: float=game.world.time
			await save_view(game.view.get_viewport(),"motion/"+tag+"-before")
			game.perform("attack")
			var damage: int=before-wolf.hp
			var bow: bool=weapon=="shortbow"
			check(damage>0 and game.world.time==start and p.direction==dir and p.equipment.weapon==weapon,"instant damage "+tag)
			if bow:
				check(is_equal_approx(p.shot_time,0.2) and p.shot_x==wolf.x and p.shot_y==wolf.y,"projectile released "+tag)
			# No world tick between the command, damage reading and first draw.
			for i in range(9):
				if i>0:
					Rules.tick(game.world,1.0/16)
					game.view.clock=i/16.0
					game.refresh()
				var pose: Dictionary=game.view.visual_motion.observe(p,game.view.clock)
				if bow:
					check(pose.state=="ranged" and pose.frame==[5,5,6,7,7,7,7,7,7][i] and (p.shot_time>0)==(i<4),"ranged phase "+tag+str(i))
				elif i<8:
					check(pose.state=="melee" and pose.frame==[2,3,4,5,6,7,7,7][i],"melee phase "+tag+str(i))
				else:
					check(pose.state=="idle","attack end "+tag)
				check(wolf.hp==before-damage and pose.direction==dir,"single damage "+tag+str(i))
				var path: String="motion/%s-%02d" % [tag,i]
				await save_view(game.view.get_viewport(),path)
				trace.append({"weapon":weapon,"direction":dir,"sample":i,"elapsed_ms":i*62.5,"state":pose.state,"frame":pose.frame,"hp_before":before,"hp":wolf.hp,"attack":p.attack,"shot_time":p.shot_time,"origin":[p.x,p.y],"enemy":[wolf.x,wolf.y],"image":path+".png"})
	var file:=FileAccess.open(output.path_join("contacts.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(trace,"\t"))
	file.close()
	game.mode="menu"
	game.queue_free()
	await process_frame
