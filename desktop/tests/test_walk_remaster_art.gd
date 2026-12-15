extends SceneTree
# ART-CHAR-002-02: actual imported texture, route, grip, contact and attachment checks.
const Art = preload("res://art/dark_pixel/animation/character_art.gd")
const Motion = preload("res://art/dark_pixel/animation/visual_state.gd")
const LegacySockets = preload("res://art/dark_pixel/animation/weapon_sockets.gd")
const MeleeSockets = preload("res://art/dark_pixel/animation/melee_remaster/melee_sockets.gd")
const META := "res://art/dark_pixel/animation/walk_refinement/audit.json"
var failed:=0
func check(ok: bool,label: String) -> void:
	if ok:
		print("PASS: ",label)
	else:
		failed+=1
		push_error(label)
func _initialize() -> void:
	check(Art.WALK_LAYERS.size()==12,"twelve walk replacement textures")
	var images: Dictionary={}
	for key in Art.WALK_LAYERS:
		var texture: Texture2D=Art.WALK_LAYERS[key]
		check(texture!=null and texture.get_size()==Vector2(1152,864),"walk atlas size "+String(key))
		if texture==null:
			quit(1)
			return
		var img: Image=texture.get_image()
		images[key]=img
		check(img.get_region(Rect2i(0,0,1152,288)).get_used_rect().size==Vector2i.ZERO,"reserved idle rows blank "+String(key))
	var data=JSON.parse_string(FileAccess.get_file_as_string(META))
	if not data is Dictionary or not data.has("slots") or data.slots.size()!=32 or not data.has("subslots") or data.subslots.size()!=128:
		push_error("Missing or invalid walk metadata")
		quit(1)
		return
	var seen: Dictionary={}
	for slot in data.subslots:
		var dir: String=slot.direction
		var frame: int=int(slot.frame)
		var subframe: int=int(slot.subframe)
		var phase: int=int(slot.phase)
		var src: Rect2=Art.render_source({"state":"walk","direction":dir,"frame":frame,"walk_subframe":subframe})
		var cell_meta:=Vector2(int(slot.cell[0]),int(slot.cell[1]))*72.0
		check(src.position==cell_meta,"subpose atlas address "+dir+str(phase))
		var pose: Dictionary=Motion.choose({"motion":0.12,"steps":(phase+0.5)/8.0,"direction":dir},0.0)
		check(pose.frame==frame and pose.walk_subframe==subframe,"subpose selection without logical phase change "+dir+str(phase))
		check(not seen.has(src.position),"unique slot "+dir+str(frame))
		seen[src.position]=true
		var cell: Vector2i=Vector2i(src.position)
		for key in Art.LAYERS:
			var expected: Texture2D=Art.WALK_LAYERS.get(key,Art.LAYERS[key])
			check(Art.texture_for(key,src)==expected,"walk route "+String(key)+" "+dir+str(frame))
			if images.has(key):
				var img: Image=images[key]
				var box: Rect2i=img.get_region(Rect2i(src)).get_used_rect()
				check(box.size.x>0 and box.position.x>=2 and box.position.y>=2 and box.end.x<=70 and box.end.y<=70,"walk padding "+String(key)+" "+dir+str(frame))
		var grip:=Vector2i(int(slot.grip[0]),int(slot.grip[1]))
		var skin_img: Image=images.skin
		var sword_img: Image=images.sword
		var bow_img: Image=images.bow
		var base_img: Image=images.base
		check(skin_img.get_pixelv(cell+grip).a>0.0,"hand grip alpha "+dir+str(frame))
		check(sword_img.get_pixelv(cell+grip).to_rgba32()==Color8(118,87,61,255).to_rgba32(),"sword grip "+dir+str(frame))
		check(bow_img.get_pixelv(cell+grip).to_rgba32()==Color8(100,80,59,255).to_rgba32(),"bow grip "+dir+str(frame))
		for foot in slot.feet:
			var point:=Vector2i(int(foot.point[0]),int(foot.point[1]))
			check(base_img.get_pixelv(cell+point).a>0.0,"foot reference alpha "+dir+str(frame))
		var socket:=Vector2(int(slot.effect_socket[0]),int(slot.effect_socket[1]))
		check(Art.sword_socket_for(src)==socket and sword_img.get_pixelv(cell+Vector2i(socket)).a>0.0,"walk sword sparkle socket "+dir+str(frame))
	check(seen.size()==128,"128 addressable walk subposes")
	for dir in Motion.DIRECTIONS:
		for f in range(8):
			check(Art.render_source({"state":"walk","direction":dir,"frame":f})==Motion.region("walk",dir,f),"legacy explicit key pose "+dir+str(f))
	for state in Motion.ROWS:
		if state=="walk":
			continue
		var span: Vector2i=Motion.ROWS[state]
		for dir in Motion.DIRECTIONS:
			for frame in range(span.y):
				var src: Rect2=Motion.region(state,dir,frame)
				var index:=int(src.position.y/72)*4+int(src.position.x/72)
				var socket: Array=LegacySockets.SWORD[index]
				var expected:=Vector2(socket[0],socket[1])
				if state=="melee":
					expected=MeleeSockets.SWORD[index-80]
				check(Art.sword_socket_for(src)==expected,"non-walk socket contract "+String(state)+String(dir)+str(frame))
	quit(1 if failed else 0)
