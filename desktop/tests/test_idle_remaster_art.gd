extends SceneTree
# ART-CHAR-002: idle routing contract; run after Godot editor import.
const Art = preload("res://art/dark_pixel/animation/character_art.gd")
const Motion = preload("res://art/dark_pixel/animation/visual_state.gd")
var failures: Array[String] = []

func check(ok: bool, label: String) -> void:
	if ok:
		print("PASS: ",label)
	else:
		failures.append(label)

func _initialize() -> void:
	check(Art.IDLE_LAYERS.size()==10,"ten idle replacement layers")
	for key in Art.IDLE_LAYERS:
		var texture: Texture2D=Art.IDLE_LAYERS[key]
		check(texture!=null and texture.get_size()==Vector2(288,288),"idle atlas size "+String(key))
	for direction in Motion.DIRECTIONS:
		for frame in range(4):
			var region: Rect2=Motion.region("idle",direction,frame)
			for key in Art.LAYERS:
				var expected: Texture2D=Art.IDLE_LAYERS.get(key,Art.LAYERS[key])
				check(Art.texture_for(key,region)==expected,"idle route "+String(key)+" "+String(direction)+" "+str(frame))
		for state in Motion.ROWS:
			if state=="idle":
				continue
			var span: Vector2i=Motion.ROWS[state]
			for frame in range(span.y):
				var region: Rect2=Motion.region(state,direction,frame)
				for key in Art.LAYERS:
					# Walk now has its own explicit routing contract. Every other original slot stays untouched.
					var expected: Texture2D=Art.WALK_LAYERS.get(key,Art.LAYERS[key]) if state=="walk" else Art.LAYERS[key]
					if Art.texture_for(key,region)!=expected:
						failures.append("non-idle route "+String(state)+" "+String(key))
	print("ART-CHAR-002 idle routing failures: ",failures)
	quit(0 if failures.is_empty() else 1)
