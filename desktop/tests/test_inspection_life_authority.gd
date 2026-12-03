extends SceneTree
const Main = preload("res://main.gd")
const World = preload("res://world.gd")
var failures := 0
func check(ok: bool,label: String) -> void:
	if ok: print("PASS: ",label)
	else:
		failures += 1
		push_error(label)
func _initialize() -> void:
	var game := Main.new()
	game.mode = "server"
	game.world = World.fresh()
	World.born(game.world,"a","A")
	World.born(game.world,"b","B")
	game.peers = {10:"a",20:"b"}
	var old_life: String = game.world.people.a.life
	check(game.inspection_request_allowed(10,old_life),"mapped current life accepted")
	check(not game.inspection_request_allowed(30,old_life),"unregistered peer denied")
	check(not game.inspection_request_allowed(10,""),"old protocol missing life denied")
	check(not game.inspection_request_allowed(10,game.world.people.b.life),"other player life denied")
	check(not game.inspection_request_allowed(10,"forged"),"forged life denied")
	game.peers.erase(10)
	game.peers[11] = "a"
	check(not game.inspection_request_allowed(10,old_life) and game.inspection_request_allowed(11,old_life),"reconnect changes peer not life")
	World.die(game.world,"a","fixture")
	World.born(game.world,"a","Next")
	var current: String = game.world.people.a.life
	check(current != old_life and not game.inspection_request_allowed(11,old_life),"delayed previous life denied")
	var before: Dictionary = game.world.duplicate(true)
	check(not game.inspect_chapter1("a","last_promise",old_life).recorded and game.world==before,"stale request cannot mutate new life")
	game.world.people.a.x = 16.0
	game.world.people.a.y = 7.0
	check(game.inspection_request_allowed(11,current) and game.inspect_chapter1("a","last_promise",current).recorded,"current successor can discover")
	before = game.world.duplicate(true)
	check(not game.inspect_chapter1("a","last_promise",current).recorded and game.world==before,"repeat current request cannot duplicate")
	game.mode = "client"
	check(not game.inspection_request_allowed(11,current),"client cannot authorize")
	game.free()
	quit(1 if failures else 0)
