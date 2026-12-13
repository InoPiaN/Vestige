extends "res://tests/capture_dark_pixel.gd"
const Legacy=preload("res://tests/fixtures/qa002_character_art.gd")
class Comparison extends Node2D:
	var entries: Array=[]
	func _draw() -> void:
		for e in entries:
			var at: Vector2=e.at
			draw_string(ThemeDB.fallback_font,at+Vector2(-32,-34),e.label,HORIZONTAL_ALIGNMENT_LEFT,-1,10,Color.WHITE)
			if e.has("npc"):
				NPC.draw_sprite(self,e.npc,at.x,at.y,e.direction)
			elif e.get("legacy",false):
				Legacy.draw_person(self,e.person,e.visual,e.clock,at.x,at.y)
			else:
				Art.draw_person(self,e.person,e.visual,e.clock,at.x,at.y)

func capture_extra(vp: SubViewport) -> void:
	for child in vp.get_children(): child.queue_free()
	await process_frame
	var canvas:=Comparison.new()
	canvas.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	vp.add_child(canvas)
	for d in range(4):
		for old in [true,false]:
			var e:=entry(person(),"idle",Motion.DIRECTIONS.keys()[d],0,("old " if old else "new ")+Motion.DIRECTIONS.keys()[d],Vector2(85+d*145,90 if old else 190))
			e.legacy=old
			e.clock=0.0
			canvas.entries.append(e)
		for i in range(3):
			canvas.entries.append({"npc":["bran","sera","kael"][i],"direction":Motion.DIRECTIONS.keys()[d],"at":Vector2(85+d*145,280+i*80),"label":["bran","sera","kael"][i]})
	canvas.queue_redraw()
	await save_view(vp,"old-new-npc-directions")
	# Both renderers use identical timing, equipment and nearest sampling.
	for kind in ["idle","idle-to-walk"]:
		for f in range(40):
			canvas.entries=[]
			for d in range(4):
				for old in [true,false]:
					var p:=person()
					p.direction=Motion.DIRECTIONS.keys()[d]
					if kind=="idle-to-walk" and f>=20:
						p.motion=0.12
						p.steps=(f-20)*0.05*3.2*2.5
					var e:=entry(p,"idle",p.direction,0,("old " if old else "new ")+p.direction,Vector2(85+d*145,140 if old else 250))
					e.visual=Motion.choose(p,f*0.05)
					e.clock=f*0.05
					e.legacy=old
					canvas.entries.append(e)
			canvas.queue_redraw()
			await save_view(vp,"motion/"+kind+"-%02d" % f)
