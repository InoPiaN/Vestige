extends SceneTree
## Isolated adapter transport probe. This is not a production gameplay RPC.
const A = preload("res://story/story_progress_content.gd")
const B = preload("res://content/content_binding.gd")
const F = preload("res://tests/fixtures/story_progress_fixture.gd")
const Store = preload("res://core/module_store.gd")
class Endpoint extends Node:
	var runtime: Node
	var adapter
	var path := ""
	var server := false
	var phase := "primary"
	var world := {"people":{"primary":{"life":"original"},"observer":{"life":"observer_life"}}}
	var sessions := {}
	# Fixed fixture credentials stand in for existing authenticated player mapping.
	@rpc("any_peer","call_remote","reliable")
	func exercise(token: String, requested_life: String, operation: String) -> void:
		if not server: return
		var peer := multiplayer.get_remote_sender_id()
		if peer not in multiplayer.get_peers(): return
		var actor: String = {"fixture_primary_secret":"primary","fixture_observer_secret":"observer"}.get(token,"")
		if actor.is_empty() or (sessions.has(peer) and sessions[peer] != actor):
			result.rpc_id(peer,{"unauthorized":true})
			return
		sessions[peer] = actor
		var checks := {}
		if actor == "observer":
			checks.isolated = adapter.progress(runtime,world,actor,"observer_life").events.is_empty()
			checks.forged = not adapter.submit(runtime,world,actor,"original","forged","test.progress.start","test.progress.left")
		elif operation == "primary":
			checks.started = adapter.submit(runtime,world,actor,requested_life,"primary_start","test.progress.start","test.progress.left")
			checks.duplicate = not adapter.submit(runtime,world,actor,requested_life,"primary_start","test.progress.finish")
			checks.saved = Store.save(runtime,path)
		elif operation == "reconnect":
			checks.restored = adapter.progress(runtime,world,actor,requested_life).events.size() == 1
			checks.receipt = not adapter.submit(runtime,world,actor,requested_life,"primary_start","test.progress.finish")
			checks.continued = adapter.submit(runtime,world,actor,requested_life,"primary_finish","test.progress.finish")
			checks.saved = Store.save(runtime,path)
		elif operation == "reborn":
			world.people.primary.life = "successor"
			checks.stale = not adapter.submit(runtime,world,actor,requested_life,"late","test.progress.end")
			checks.empty = adapter.progress(runtime,world,actor,"successor").events.is_empty()
			checks.current = adapter.submit(runtime,world,actor,"successor","successor_start","test.progress.start","test.progress.right")
			checks.old_retained = runtime.state_for(adapter.module_id()).people.primary.original.events.size() == 2
			checks.saved = Store.save(runtime,path)
		# Never transmit runtime.snapshot() or another actor's state.
		result.rpc_id(peer,checks)
	@rpc("authority","call_remote","reliable")
	func result(checks: Dictionary) -> void:
		if server: return
		var ok := not checks.is_empty() and not checks.has("unauthorized")
		for value in checks.values(): ok = ok and value == true
		print("STORY_ENET_PASS " + phase + " " + JSON.stringify(checks) if ok else "STORY_ENET_FAIL " + JSON.stringify(checks))
		get_tree().quit(0 if ok else 1)
var endpoint: Endpoint
var started := 0
func _initialize() -> void: call_deferred("run")
func run() -> void:
	endpoint = Endpoint.new()
	endpoint.name = "StoryProbe"
	root.add_child(endpoint)
	for arg in OS.get_cmdline_user_args():
		if arg == "--fixture-server": endpoint.server = true
		if arg.begins_with("--world-file="): endpoint.path = arg.trim_prefix("--world-file=")
		if arg == "--observer": endpoint.phase = "observer"
		if arg == "--reconnect": endpoint.phase = "reconnect"
		if arg == "--reborn": endpoint.phase = "reborn"
	endpoint.adapter = A.new(F.definition())
	var bound := B.build([endpoint.adapter.definition()],{endpoint.adapter.module_id():endpoint.adapter},"server" if endpoint.server else "client",true)
	endpoint.runtime = bound.runtime
	endpoint.add_child(endpoint.runtime)
	if endpoint.server and FileAccess.file_exists(endpoint.path) and not Store.restore(endpoint.runtime,endpoint.path):
		quit(1)
		return
	endpoint.runtime.enable_module(endpoint.adapter.module_id())
	var net := ENetMultiplayerPeer.new()
	if endpoint.server: net.set_bind_ip("127.0.0.1")
	var error := net.create_server(27183,4) if endpoint.server else net.create_client("127.0.0.1",27183)
	if error != OK:
		quit(1)
		return
	endpoint.multiplayer.server_relay = false
	endpoint.multiplayer.multiplayer_peer = net
	if endpoint.server: print("STORY_SERVER_READY")
	else:
		endpoint.multiplayer.connected_to_server.connect(func(): endpoint.exercise.rpc_id(1,"fixture_observer_secret" if endpoint.phase == "observer" else "fixture_primary_secret","observer_life" if endpoint.phase == "observer" else "original",endpoint.phase))
	started = Time.get_ticks_msec()
func _process(_delta: float) -> bool:
	if started > 0 and Time.get_ticks_msec() - started > 30000: quit(1)
	return false
