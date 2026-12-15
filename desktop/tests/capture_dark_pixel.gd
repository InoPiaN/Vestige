extends SceneTree
## Real renderer evidence. Synthetic worlds only; never reads production saves.
const Motion=preload("res://art/dark_pixel/animation/visual_state.gd")
const Art=preload("res://art/dark_pixel/animation/character_art.gd")
const NPC=preload("res://art/placeholders/chapter1_character_art.gd")
const Paths=preload("res://tests/fixtures/test_paths.gd")
const Rules=preload("res://world.gd")
var output: String
var failures:=0
var live_view: CanvasItem
class Sheet extends Node2D:
	var entries: Array=[]
	func _draw() -> void:
		for e in entries:
			var at: Vector2=e.at
			draw_string(ThemeDB.fallback_font,at+Vector2(-30,-30),e.label,HORIZONTAL_ALIGNMENT_LEFT,-1,10,Color.WHITE)
			if e.has("npc"):
				NPC.draw_sprite(self,e.npc,at.x,at.y,e.direction,e.get("person",{}))
			else:
				Art.draw_person(self,e.person,e.visual,e.get("clock",0.0),at.x,at.y)
			if e.get("anchor",false):
				draw_line(at+Vector2(-14,0),at+Vector2(14,0),Color.CYAN,0.5)
				draw_line(at+Vector2(0,-4),at+Vector2(0,10),Color.CYAN,0.5)

func check(ok: bool,label: String) -> void:
	if ok: print("PASS: ",label)
	else:
		failures+=1
		push_error(label)
func _initialize() -> void: call_deferred("run")
func save_view(v: Viewport,name: String) -> void:
	if is_instance_valid(live_view): live_view.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var img:=v.get_texture().get_image()
	check(not img.is_empty() and img.save_png(output.path_join(name+".png"))==OK,"capture "+name)
func person() -> Dictionary:
	return {"alive":true,"look":{"skin":0,"hair":0,"hair_color":0,"cloth":0},"equipment":{"body":"cloth","head":"none","cloak":"none","weapon":"iron_sword"},"equipped_ids":{"weapon":"sword","body":"armor"},"gear_instances":{"sword":"iron_sword","armor":"iron_armor"},"gear_quality":{"sword":{"upgrade":0},"armor":{"upgrade":0}}}
func entry(p: Dictionary,state: String,direction: String,frame: int,label: String,at: Vector2) -> Dictionary:
	return {"person":p,"visual":{"state":state,"direction":direction,"frame":frame,"visible":true},"label":label,"at":at}
func run() -> void:
	if DisplayServer.get_name()=="headless":
		push_error("Real renderer required")
		quit(1)
		return
	output=OS.get_environment("VESTIGE_VISUAL_OUTPUT")
	if output.is_empty(): output=ProjectSettings.globalize_path("res://../artifacts/qa/dark-pixel-character/rendered")
	DirAccess.make_dir_recursive_absolute(output.path_join("motion"))
	print("RENDERER: ",RenderingServer.get_video_adapter_name()," / ",DisplayServer.get_name())
	# Instantiate the shipped main scene, including its real HUD and interaction UI.
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.save_path=Paths.path("art-validation-world.json")
	game.start_single()
	live_view=game.view
	check(game.mode=="single","main scene synthetic single world")
	await save_view(root,"village")
	var overlay=load("res://tests/p1h_visual_collision_overlay.gd").new()
	game.view.add_child(overlay)
	await save_view(root,"collision")
	overlay.queue_free()
	var p: Dictionary=game.world.people.local
	# Drive real input polling, world rules and hero rendering together.
	p.x=9.0
	p.y=9.0
	game.view.set_process(false)
	# Capture movement via the normal physical-key poll. Unrelated window
	# shortcuts can open a modal and pause the single-player physics loop.
	var hotkeys_enabled: bool = game.is_processing_unhandled_key_input()
	game.set_process_unhandled_key_input(false)
	var movement_key:=InputEventKey.new()
	movement_key.physical_keycode=KEY_D
	movement_key.pressed=true
	Input.parse_input_event(movement_key)
	await process_frame
	for i in range(20):
		# OS window focus notifications can clear a synthetic held key between
		# screenshots. Reassert/flush the scripted input for each sampled tick.
		Input.parse_input_event(movement_key)
		Input.flush_buffered_events()
		game._physics_process(0.05)
		check(not game.requests.visible and is_equal_approx(p.x,9.0+0.16*(i+1)) and is_equal_approx(p.y,9.0),"uninterrupted village step %d" % i)
		game.view.clock=i*0.05
		game.view.queue_redraw()
		await save_view(root,"motion/world-walk-%02d" % i)
	check(is_equal_approx(p.x,12.2),"real input keeps 3.2 speed through visual run")
	check(game.view.visual_motion.observe(p,0.96).state=="walk","same speed retains grounded walk")
	movement_key.pressed=false
	Input.parse_input_event(movement_key)
	Input.flush_buffered_events()
	await process_frame
	game._physics_process(0.2)
	check(p.motion==0,"real input release returns to idle")
	game.set_process_unhandled_key_input(hotkeys_enabled)
	var start:=Vector2(p.x,p.y)
	game.perform("dodge")
	for i in range(8):
		Rules.move(game.world,"local",Vector2.RIGHT,0.05)
		Rules.tick(game.world,0.05)
		game.view.clock=1.2+i*0.05
		game.refresh()
		game.view.queue_redraw()
		await save_view(root,"motion/world-dodge-%02d" % i)
	check(is_equal_approx(p.x-start.x,2.32),"dodge rule moves 5.8 units per second")
	Rules.tick(game.world,0.05) # Complete dodge before the separate combat fixture.
	for weapon in ["iron_sword","shortbow"]:
		p.x=game.world.wolf.x-1.0
		p.y=game.world.wolf.y
		p.hurt=0.0
		p.attack=0.0
		p.stamina=100
		if weapon=="iron_sword": p.sword=1
		else: p.belongings.shortbow=1
		p.equipment.weapon=weapon
		var weapon_id: String="gear-qa-"+weapon
		p.equipped_ids.weapon=weapon_id
		p.gear_instances[weapon_id]=weapon
		p.gear_condition[weapon_id]=100
		game.world.wolf.hp=100
		game.perform("attack")
		check(p.equipment.weapon==weapon,"combat fixture retains real equipped weapon "+weapon)
		print("CONTACT_SAMPLE: ",weapon," hp=",game.world.wolf.hp," visual=",Motion.choose(p,0)," attack=",p.attack," shot=",p.shot_time," hurt=",p.hurt)
		check(game.world.wolf.hp<100 and Motion.choose(p,0).frame==(5 if weapon=="shortbow" else 2),"immediate hit matches visual contact "+weapon)
		await save_view(root,"combat-initial-"+weapon)
		for i in range(15):
			Rules.tick(game.world,0.05)
			game.view.clock=2.0+i*0.05
			game.refresh()
			game.view.queue_redraw()
			await save_view(root,"motion/world-"+weapon+"-%02d" % i)
	# Creation preview uses the actual portrait subclass and selected look.
	game.open_dressing("first")
	await save_view(root,"creation-preview")
	check(game.portrait.person.look==game.chosen_look,"creation preview receives cleaned selected appearance")
	game.dressing.hide()
	p.x=9.0
	p.y=9.0
	p.hp=100
	p.hurt=0.0
	game.refresh()
	for id in ["bran","sera","kael"]:
		var target: Dictionary=preload("res://story/chapter1_dialogue.gd").NPCS[id]
		p.x=target.x
		p.y=target.y
		game.refresh()
		game.start_chapter1_dialogue()
		check(game.dialogue_npc==id and game.panel.visible,"real dialogue "+id)
		await save_view(root,"dialogue-"+id)
		game.finish_chapter1_dialogue()
	game.mode="menu"
	game.queue_free()
	await process_frame
	var vp:=SubViewport.new()
	vp.size=Vector2i(1280,960)
	vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	vp.canvas_transform=Transform2D(0,Vector2(2,2),0,Vector2.ZERO)
	var sheet:=Sheet.new()
	sheet.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	vp.add_child(sheet)
	for state in Motion.ROWS:
		sheet.entries=[]
		for d in range(4):
			for f in range(Motion.ROWS[state].y):
				var q:=person()
				if state=="ranged": q.equipment.weapon="shortbow"
				sheet.entries.append(entry(q,state,Motion.DIRECTIONS.keys()[d],f,"%s %s %d" %[state,Motion.DIRECTIONS.keys()[d],f],Vector2(40+f*78,70+d*100)))
		sheet.queue_redraw()
		await save_view(vp,"frames-"+state)
	# Every appearance value plus equipment, hidden hood, and grades in each direction.
	var variants: Array=[]
	for key in ["skin","hair","hair_color","cloth"]:
		for value in range(3 if key in ["skin","hair"] else 4):
			var q:=person()
			q.look[key]=value
			variants.append({"p":q,"label":key+str(value)})
	for body in ["cloth","leather","iron_armor"]:
		for grade in range(4):
			var q:=person()
			q.equipment.body=body
			q.gear_instances.armor=body
			q.gear_quality.armor.upgrade=grade
			q.gear_quality.sword.upgrade=grade
			variants.append({"p":q,"label":body+" +"+str(grade)})
	for kind in ["none","shortbow","hood","hidden-hood","cloak"]:
		var q:=person()
		if kind in ["none","shortbow"]: q.equipment.weapon=kind
		elif kind=="cloak":
			q.equipment.cloak="traveler"
			q.equipment.body="iron_armor"
		else:
			q.equipment.head="hood"
			q.hide_helmet=kind=="hidden-hood"
		variants.append({"p":q,"label":kind})
	for d in Motion.DIRECTIONS:
		sheet.entries=[]
		for i in range(variants.size()):
			sheet.entries.append(entry(variants[i].p,"idle",d,0,variants[i].label,Vector2(45+(i%8)*78,75+(i/8)*100)))
		sheet.queue_redraw()
		await save_view(vp,"equipment-"+d)
	sheet.entries=[]
	for d in range(4):
		var e:=entry(person(),"idle",Motion.DIRECTIONS.keys()[d],0,Motion.DIRECTIONS.keys()[d],Vector2(90+d*130,120))
		e.anchor=true
		sheet.entries.append(e)
	for i in range(3):
		for d in range(4):
			sheet.entries.append({"npc":["bran","sera","kael"][i],"direction":Motion.DIRECTIONS.keys()[d],"at":Vector2(90+d*130,220+i*90),"label":["bran","sera","kael"][i]})
	sheet.queue_redraw()
	await save_view(vp,"directions-and-feet")
	for id in ["bran","sera","kael"]:
		sheet.entries=[]
		for d in range(4):
			for f in range(8):
				sheet.entries.append({"npc":id,"direction":Motion.DIRECTIONS.keys()[d],"person":{"motion":0.12,"steps":f/2.0},"at":Vector2(40+f*78,75+d*100),"label":id+" "+str(f)})
		sheet.queue_redraw()
		await save_view(vp,"npc-walk-"+id)
	# 20 fps movie input: all four directions, same runtime timer selection.
	for state in ["walk","melee","ranged","dodge","death"]:
		for f in range(20):
			sheet.entries=[]
			for d in range(4):
				var q:=person()
				q.direction=Motion.DIRECTIONS.keys()[d]
				var elapsed: float=f/20.0
				if state=="walk":
					q.motion=0.12
					q.steps=elapsed*8
				elif state=="melee": q.attack=maxf(0,0.5-elapsed)
				elif state=="ranged":
					q.attack=maxf(0,0.7-elapsed)
					q.equipment.weapon="shortbow"
				elif state=="dodge": q.dodge=maxf(0,0.4-elapsed)
				else: q.alive=false
				var e:=entry(q,state,q.direction,0,state+" "+q.direction,Vector2(85+d*140,150))
				e.visual=Motion.choose(q,elapsed,false,elapsed if state=="death" else -1.0)
				e.anchor=true
				sheet.entries.append(e)
			sheet.queue_redraw()
			await save_view(vp,"motion/%s-%02d" %[state,f])
	await capture_extra(vp)
	print("CAPTURE_FAILURES: ",failures)
	quit(1 if failures else 0)

func capture_extra(_viewport: SubViewport) -> void:
	pass
