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
	# Both old and new use the exact same actual attack schedule. Show idle and walking entry separately.
	for mode in ["idle","walk"]:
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
					var e:=entry(p,"idle",dir,0,("old " if old else "new ")+dir,Vector2(85+145*Motion.DIRECTIONS[dir],140 if old else 250))
					e.visual=Motion.choose(p,t)
					e.clock=t
					e.legacy=old
					canvas.entries.append(e)
			canvas.queue_redraw()
			await save_view(vp,"motion/"+mode+"-melee-%02d" % tick)
