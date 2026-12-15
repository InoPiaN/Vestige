extends SceneTree
# ART-CHAR-002-03: compare non-melee routes against the exact 02B renderer.
const Art=preload("res://art/dark_pixel/animation/character_art.gd")
const Previous=preload("res://tests/fixtures/qa_02b_character_art.gd")
const Motion=preload("res://art/dark_pixel/animation/visual_state.gd")
const META="res://art/dark_pixel/animation/melee_remaster/audit.json"
var failures: Array[String]=[]
func check(ok: bool,label: String) -> void:
	if ok:
		print("PASS: ",label)
	else:
		failures.append(label)
		push_error(label)
func _initialize() -> void:
	check(Art.MELEE_LAYERS.size()==12,"twelve melee replacement layers")
	var images: Dictionary={}
	for key in Art.MELEE_LAYERS:
		var texture: Texture2D=Art.MELEE_LAYERS[key]
		check(texture!=null and texture.get_size()==Vector2(288,2016),"melee atlas "+String(key))
		if texture==null:
			quit(1)
			return
		var img: Image=texture.get_image()
		images[key]=img
		check(img.get_region(Rect2i(0,0,288,1440)).get_used_rect().size==Vector2i.ZERO,"reserved rows blank "+String(key))
	var data=JSON.parse_string(FileAccess.get_file_as_string(META))
	if not data is Dictionary or not data.has("slots") or data.slots.size()!=32:
		push_error("Missing or invalid melee metadata")
		quit(1)
		return
	var seen: Dictionary={}
	for slot in data.slots:
		var dir: String=slot.direction
		var f: int=int(slot.frame)
		var src: Rect2=Motion.region("melee",dir,f)
		var cell:=Vector2i(src.position)
		check(not seen.has(cell),"unique melee slot "+dir+str(f))
		seen[cell]=true
		check(cell==Vector2i(int(slot.cell[0]),int(slot.cell[1]))*72,"melee cell address")
		for key in Art.LAYERS:
			var expected: Texture2D=Art.MELEE_LAYERS.get(key,Art.LAYERS[key])
			check(Art.texture_for(key,src)==expected,"melee route "+String(key)+dir+str(f))
			if images.has(key):
				var im: Image=images[key]
				var box: Rect2i=im.get_region(Rect2i(src)).get_used_rect()
				if key=="effect" and not f in [2,3,4]:
					check(box.size==Vector2i.ZERO,"no contact arc outside strike/follow-through "+dir+str(f))
				else:
					check(box.size.x>0 and box.position.x>=2 and box.position.y>=2 and box.end.x<=70 and box.end.y<=70,"melee cell padding "+String(key)+dir+str(f))
		var skin_img: Image=images.skin
		var sword_img: Image=images.sword
		var base_img: Image=images.base
		var grip:=Vector2i(int(slot.grip[0]),int(slot.grip[1]))
		check(skin_img.get_pixelv(cell+grip).a>0.0 and sword_img.get_pixelv(cell+grip).to_rgba32()==Color8(118,87,61,255).to_rgba32(),"melee grip "+dir+str(f))
		for foot in slot.feet:
			var point:=Vector2i(int(foot.point[0]),int(foot.point[1]))
			check(base_img.get_pixelv(cell+point).a>0.0,"melee foot alpha "+dir+str(f))
		var socket:=Vector2(float(slot.effect_socket[0]),float(slot.effect_socket[1]))
		check(Art.sword_socket_for(src).is_equal_approx(socket) and sword_img.get_pixelv(cell+Vector2i(socket.round())).a>0.0,"melee sword sparkle "+dir+str(f))
		if f==7:
			var idle: Rect2=Motion.region("idle",dir,0)
			for key in Art.MELEE_LAYERS:
				if key=="effect":
					continue
				var im: Image=images[key]
				check(im.get_region(Rect2i(src)).get_data()==Art.texture_for(key,idle).get_image().get_region(Rect2i(idle)).get_data(),"final melee restores exact idle0 "+String(key)+dir)
	check(seen.size()==32,"all 32 melee slots")
	for dir in Motion.DIRECTIONS:
		for i in range(8):
			var remaining: float=0.5-(i+0.5)*0.5/8.0
			var pose: Dictionary=Motion.choose({"attack":remaining,"direction":dir,"equipment":{"weapon":"iron_sword"}},0.0)
			check(pose.state=="melee" and pose.frame==[2,3,4,5,6,7,7,7][i],"existing contact/recovery schedule "+dir+str(i))
		var first: Dictionary=Motion.choose({"attack":0.5,"direction":dir,"equipment":{"weapon":"iron_sword"}},0.0)
		check(first.frame==2,"contact immediately "+dir)
		var bow: Dictionary=Motion.choose({"attack":0.7,"shot_time":0.2,"direction":dir,"equipment":{"weapon":"shortbow"}},0.0)
		check(bow.state=="ranged" and bow.frame==5,"ranged contact preserved "+dir)
	for state in Motion.ROWS:
		if state=="melee":
			continue
		var span: Vector2i=Motion.ROWS[state]
		for dir in Motion.DIRECTIONS:
			for f in range(span.y):
				for subframe in range(4 if state=="walk" else 1):
					var visual: Dictionary={"state":state,"direction":dir,"frame":f,"walk_subframe":subframe}
					var src: Rect2=Art.render_source(visual)
					check(src==Previous.render_source(visual),"non-melee source preserved "+String(state)+dir+str(f)+str(subframe))
					for key in Art.LAYERS:
						check(Art.texture_for(key,src)==Previous.texture_for(key,src),"non-melee texture preserved "+String(state)+String(key)+dir+str(f)+str(subframe))
					check(Art.sword_socket_for(src)==Previous.sword_socket_for(src),"non-melee socket preserved "+String(state)+dir+str(f)+str(subframe))
	print("ART-CHAR-002-03 failures: ",failures)
	quit(0 if failures.is_empty() else 1)
