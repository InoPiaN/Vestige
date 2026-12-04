extends SceneTree
const Main = preload("res://main.gd")
const Assembly = preload("res://story/chapter1_content_assembly.gd")
const Paths = preload("res://tests/fixtures/test_paths.gd")
var failures := 0
func check(ok: bool, label: String) -> void:
	if ok: print("PASS: ",label)
	else:
		failures += 1
		push_error(label)
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var game := Main.new()
	root.add_child(game)
	game.set_physics_process(false)
	game.save_path = Paths.path("presentation.json")
	game.start_single()
	check(game.view.content_markers.size()==5,"normal single initialization supplies public presentation records")
	var before: Dictionary = game.world.duplicate(true)
	var markers: Array = Assembly.presentation(game.inspection_adapters,game.inspection_targets)
	check(game.world==before,"presentation does not change saved world state")
	check(Assembly.presentation({},{}).is_empty(),"unregistered content has no markers")
	var p: Dictionary = game.world.people[game.me]
	for marker in markers:
		p.x=marker.x
		p.y=marker.y
		game.refresh()
		check(game.view.marker_hint(marker).begins_with(marker.key),"matching interaction range and key: "+marker.label)
	check(not JSON.stringify(markers).contains("fact") and not JSON.stringify(markers).contains("inference"),"public presentation excludes private evidence text")
	game.inspection_runtime.disable_module("chapter1.dialogue")
	game.refresh()
	var npc: Dictionary = game.view.content_markers[0]
	p.x=npc.x
	p.y=npc.y
	check(game.view.marker_hint(npc)=="지금은 이용 불가","disabled NPC keeps identity but advertises no active dialogue")
	p.room="home"
	check(game.view.marker_hint(npc).is_empty(),"no village prompt in another room")
	p.room="village"
	p.alive=false
	check(game.view.marker_hint(npc).is_empty(),"dead player receives no interaction hint")
	p.alive=true
	p.x=9
	p.y=9
	check(game.view.marker_hint(npc).is_empty(),"out of range prompt hidden")
	game.mode="menu"
	game.queue_free()
	await process_frame
	quit(0 if failures==0 else 1)
