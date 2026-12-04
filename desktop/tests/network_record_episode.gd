extends SceneTree
const Game=preload("res://tests/fixtures/record_network_game.gd")
const World=preload("res://world.gd")
const TOKEN="eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee"
const OTHER="ffffffffffffffffffffffffffffffffffffffffffffffff"
var game
var failures:=0
func check(ok: bool,label: String) -> void:
	if ok: print("PASS: ",label)
	else: failures+=1;push_error(label)
func pause(seconds: float=0.2) -> void: await create_timer(seconds).timeout
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var args:=OS.get_cmdline_user_args()
	var file:=""
	for arg in args:
		if arg.begins_with("--world-file="): file=arg.trim_prefix("--world-file=")
	if not file.begins_with("/tmp/vestige-"): quit(1);return
	game=Game.new();game.name="Vestige";root.add_child(game);game.set_physics_process(false)
	if "--fixture-server" in args:
		if not FileAccess.file_exists(file):
			var w:=World.fresh();World.born(w,TOKEN,"Synthetic");World.born(w,OTHER,"Observer")
			World.save_world(w,file)
		game.start_server();return
	var observer: bool="--observer" in args
	var net:=ENetMultiplayerPeer.new()
	if net.create_client("127.0.0.1",27180)!=OK: quit(1);return
	game.mode="connecting";game.multiplayer.multiplayer_peer=net
	game.multiplayer.connected_to_server.connect(func():game.register_player.rpc_id(1,OTHER if observer else TOKEN,"Synthetic"))
	for i in range(100):
		if game.mode=="client":break
		await pause(0.1)
	if game.mode!="client":push_error("connect timeout");quit(1);return
	if observer:
		for i in range(45):
			game.fixture_sync.rpc_id(1);await pause()
			if game.world.has("record_archive") or not game.world.get("record_archive_view",{}).get("flags",{}).is_empty(): failures+=1
		check(failures==0,"concurrent observer receives no other life archive")
	elif "--reconnect" in args:
		check(game.world.record_archive_view.flags.get("observed",false),"reconnect restores completed private episode")
	elif "--reborn" in args:
		var old_life: String=game.world.people[game.me].life
		game.fixture_reborn.rpc_id(1);await pause(0.4)
		game.fixture_place.rpc_id(1,"sera");await pause()
		game.record_episode_open.rpc_id(1,old_life);await pause()
		check(game.world.record_archive_view.flags.is_empty() and game.local_record_token.is_empty(),"old life delayed request rejected after rebirth")
		game.record_episode_open.rpc_id(1,game.world.people[game.me].life);await pause()
		check(not game.local_record_token.is_empty(),"successor current life can request new assignment")
	else:
		for step in [["accept","sera"],["enter","house"],["list","house"],["discover","house"],["recall","bran"],["share","sera"],["report","sera"],["permit","sera"],["transfer","house"],["review","sera"],["observe","sera"]]:
			var life: String=game.world.people[game.me].life
			if step[0]!="observe":
				game.fixture_place.rpc_id(1,step[1]);await pause()
				game.record_episode_open.rpc_id(1,life);await pause()
			var token: String=game.local_record_token
			var revision: int=game.world.record_archive_view.revision
			game.record_episode_choose.rpc_id(1,life,token,step[0])
			if step[0]=="transfer": game.record_episode_choose.rpc_id(1,life,token,step[0])
			await pause()
			if step[0]=="transfer": check(game.world.record_archive_view.revision==revision+1,"simultaneous duplicate transfer commits once")
			check(game.local_record_token!=token,"authenticated episode RPC "+step[0])
		check(game.world.record_archive_view.flags.get("observed",false),"network episode reaches physical observation")
		var rev: int=game.world.record_archive_view.revision
		game.record_episode_choose.rpc_id(1,game.world.people[game.me].life,"forged","transfer");await pause()
		game.fixture_sync.rpc_id(1);await pause()
		check(game.world.record_archive_view.revision==rev,"forged repeat cannot duplicate original")
	game.multiplayer.multiplayer_peer.close()
	print("RECORD_ENET_PASS" if failures==0 else "RECORD_ENET_FAIL")
	quit(0 if failures==0 else 1)
