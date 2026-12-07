extends SceneTree
## Actual main.gd RPC/save/UI paths, with test-only content assembly and placement.
const Main = preload("res://tests/fixtures/story_network_game.gd")
const World = preload("res://world.gd")
const TOKEN = "eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee"
const OTHER = "ffffffffffffffffffffffffffffffffffffffffffffffff"
var game
var failures := 0
func check(ok: bool,label: String) -> void:
	if ok: print("PASS: ",label)
	else:
		failures += 1
		push_error(label)
func pause(seconds: float=0.25) -> void: await create_timer(seconds).timeout
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var args := OS.get_cmdline_user_args()
	var file := ""
	for arg in args:
		if arg.begins_with("--world-file="): file = arg.trim_prefix("--world-file=")
	if not file.begins_with("/tmp/vestige-"): quit(1); return
	game = Main.new()
	game.name = "Vestige"
	root.add_child(game)
	game.set_physics_process(false)
	if "--fixture-server" in args:
		if not FileAccess.file_exists(file):
			var w := World.fresh()
			World.born(w,TOKEN,"Synthetic")
			World.born(w,OTHER,"Observer")
			World.save_world(w,file)
		game.start_server()
		return
	var observer: bool = "--observer" in args
	var denied: bool = "--denied" in args
	var net := ENetMultiplayerPeer.new()
	if net.create_client("127.0.0.1",27180) != OK: quit(1); return
	game.mode = "connecting"
	game.multiplayer.multiplayer_peer = net
	game.multiplayer.connected_to_server.connect(func(): game.register_player.rpc_id(1,OTHER if observer else TOKEN,"Synthetic",'{"completed":true,"eligible":true}'))
	for i in range(100):
		if game.mode == "client" or (denied and game.mode == "menu"): break
		await pause(0.1)
	if denied:
		check(game.mode == "menu" and game.world.is_empty(),"product server rejects forged completion without exposing world")
	elif game.mode != "client":
		check(false,"actual main connection timeout")
	elif observer:
		for i in range(35):
			game.fixture_sync.rpc_id(1)
			await pause()
			if game.world.has("story_archive") or not game.world.get("story_view",[{}])[0].get("completed",[]).is_empty(): failures += 1
		check(failures == 0,"concurrent client receives only own story projection")
	elif "--reconnect" in args:
		check(game.world.story_view[0].completed == ["일기 확인"],"actual server restart restores story from v23")
		game.open_chapter1_notebook()
		check(game.panel_text.text.contains("완료 · 일기 확인"),"reconnected client N shows restored completion")
	elif "--reborn" in args:
		var old_life: String = game.world.people[game.me].life
		game.fixture_reborn.rpc_id(1)
		await pause(0.4)
		game.fixture_diary.rpc_id(1)
		await pause()
		game.command.rpc_id(1,"chapter1_inspect","last_promise",old_life)
		await pause(0.4)
		game.fixture_sync.rpc_id(1)
		await pause()
		check(game.world.story_view[0].completed.is_empty(),"late previous life RPC cannot complete successor story")
		game.command.rpc_id(1,"chapter1_inspect","last_promise",game.world.people[game.me].life)
		await pause(0.4)
		game.fixture_sync.rpc_id(1)
		await pause()
		check(game.world.story_view[0].completed == ["일기 확인"],"successor can complete with current authenticated life")
	else:
		game.fixture_diary.rpc_id(1)
		await pause()
		var life: String = game.world.people[game.me].life
		game.command.rpc_id(1,"chapter1_inspect","last_promise","forged")
		await pause(0.4)
		game.fixture_sync.rpc_id(1)
		await pause()
		check(game.world.story_view[0].completed.is_empty(),"actual command rejects forged life")
		game.command.rpc_id(1,"chapter1_inspect","last_promise",life)
		await pause(0.4)
		game.fixture_sync.rpc_id(1)
		await pause()
		check(game.world.story_view[0].completed == ["일기 확인"],"actual investigation RPC persists mapped story")
		game.command.rpc_id(1,"chapter1_inspect","last_promise",life)
		await pause(0.4)
		game.fixture_sync.rpc_id(1)
		await pause()
		check(game.world.story_view[0].completed.size() == 1,"replayed actual command cannot duplicate completion")
		check(not game.world.has("story_archive") and not JSON.stringify(game.world.story_view).contains("test.progress"),"raw archive and internal IDs absent on wire")
	if game.multiplayer.multiplayer_peer != null: game.multiplayer.multiplayer_peer.close()
	game.mode = "menu"
	game.queue_free()
	await process_frame
	if failures == 0: print("STORY_GAME_ENET_PASS")
	quit(1 if failures else 0)
