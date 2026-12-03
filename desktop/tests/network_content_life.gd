extends SceneTree
const Game = preload("res://tests/fixtures/life_authority_game.gd")
const World = preload("res://world.gd")
const TOKEN := "cccccccccccccccccccccccccccccccccccccccccccccccc"
var game
var stage := 0
var stamp := 0
var started := 0
var old_life := ""
var receipt := ""
var reconnect := false
func _initialize() -> void: call_deferred("run")
func check(ok: bool,label: String) -> bool:
	if ok: print("PASS: ",label)
	else:
		push_error(label)
		quit(1)
	return ok
func next() -> void:
	stage += 1
	stamp = Time.get_ticks_msec()
func run() -> void:
	var file := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--world-file="): file = arg.trim_prefix("--world-file=")
		if arg.begins_with("--receipt="): receipt = arg.trim_prefix("--receipt=")
	if file.is_empty() or receipt.is_empty(): quit(1); return
	reconnect = "--reconnect" in OS.get_cmdline_user_args()
	game = Game.new()
	game.name = "Vestige"
	root.add_child(game)
	game.set_physics_process(false)
	if "--fixture-server" in OS.get_cmdline_user_args():
		var w := World.fresh()
		World.born(w,TOKEN,"Observer")
		World.born(w,"dddddddddddddddddddddddddddddddddddddddddddddddd","Other")
		w.people[TOKEN].x = 16.0
		w.people[TOKEN].y = 7.0
		if not World.save_world(w,file): quit(1); return
		game.start_server()
		return
	game.mode = "connecting"
	var peer := ENetMultiplayerPeer.new()
	if peer.create_client("127.0.0.1",27180) != OK: quit(1); return
	game.multiplayer.multiplayer_peer = peer
	game.multiplayer.connected_to_server.connect(func(): game.register_player.rpc_id(1,TOKEN,"Observer"))
	started = Time.get_ticks_msec()
	stamp = started
func _process(_delta: float) -> bool:
	if game == null or game.mode == "server": return false
	if Time.get_ticks_msec()-started > 20000:
		push_error("life network timeout stage " + str(stage)); quit(1); return false
	if game.mode != "client": return false
	var p: Dictionary = game.world.people[game.me]
	if reconnect:
		if stage == 0:
			if not check(p.life == FileAccess.get_file_as_string(receipt),"reconnect preserves current life"): return false
			game.command.rpc_id(1,"chapter1_inspect","chapel_traces",p.life)
			next()
		elif Time.get_ticks_msec()-stamp>350:
			if not check(game.notice.text.contains("이미 기록") and p.story.evidence.size()==2,"reconnect valid request reaches existing duplicate guard"): return false
			print("LIFE_ENET_PASS"); quit(0)
		return false
	if stage==0:
		old_life = p.life
		var other_life := ""
		for id in game.world.people:
			if id != game.me: other_life = game.world.people[id].life
		game.command.rpc_id(1,"chapter1_inspect","last_promise",other_life)
		next()
	elif stage==1 and Time.get_ticks_msec()-stamp>350:
		if not check(not p.has("story") and game.notice.text.contains("생애"),"forged other life rejected on server"): return false
		game.command.rpc_id(1,"chapter1_inspect","last_promise")
		next()
	elif stage==2 and Time.get_ticks_msec()-stamp>350:
		if not check(not p.has("story"),"missing life old call rejected"): return false
		game.perform("chapter1_inspect","last_promise")
		next()
	elif stage==3 and p.get("story",{}).get("evidence",{}).has("last_promise"):
		if not check(p.story.evidence.size()==1,"normal life request succeeds"): return false
		game.renew_fixture_life.rpc_id(1)
		next()
	elif stage==4 and p.life != old_life and Time.get_ticks_msec()-stamp>150:
		if not check(not p.has("story"),"new life starts without predecessor evidence"): return false
		game.command.rpc_id(1,"chapter1_inspect","last_promise",old_life)
		next()
	elif stage==5 and Time.get_ticks_msec()-stamp>350:
		if not check(not p.has("story") and game.notice.text.contains("생애"),"delayed old life rejected after server death and rebirth"): return false
		game.perform("chapter1_inspect","last_promise")
		next()
	elif stage==6 and Time.get_ticks_msec()-stamp>200 and p.get("story",{}).get("evidence",{}).has("last_promise"):
		if not check(p.story.evidence.size()==1,"successor valid request succeeds"): return false
		var f := FileAccess.open(receipt,FileAccess.WRITE)
		f.store_string(p.life)
		f.close()
		game.command.rpc_id(1,"chapter1_inspect","last_promise",p.life)
		next()
	elif stage==7 and Time.get_ticks_msec()-stamp>350:
		if not check(p.story.evidence.size()==1 and game.notice.text.contains("이미 기록"),"duplicate network request creates no evidence"): return false
		game.prepare_fixture_chapel.rpc_id(1)
		next()
	elif stage==8 and Time.get_ticks_msec()-stamp>200 and p.x==27.0:
		game.perform("chapter1_inspect","chapel_traces")
		next()
	elif stage==9 and p.get("story",{}).get("evidence",{}).has("chapel_traces"):
		if not check(p.story.chapter1.evidence_links.has("E05") and p.story.evidence.size()==2,"registered E05 executes on real server beside E01"): return false
		print("LIFE_ENET_PASS"); quit(0)
	return false
