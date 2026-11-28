extends SceneTree
const Runtime = preload("res://core/module_runtime.gd")
const Store = preload("res://core/module_store.gd")
const Module = preload("res://tests/fixtures/observation_module.gd")
class Endpoint extends Node:
	var runtime: Node
	var path := ""
	var server := false
	var phase := ""
	var step := 0
	@rpc("any_peer","call_remote","reliable")
	func record(id: String, target: String) -> void:
		if not server: return
		var peer := multiplayer.get_remote_sender_id()
		if peer not in multiplayer.get_peers(): return
		var applied: bool = runtime.dispatch("test.observation",{"id":id,"type":"observation.record","payload":{"target":target}})
		var saved: bool = Store.save(runtime,path)
		result.rpc_id(peer,applied,saved,runtime.snapshot())
	@rpc("authority","call_remote","reliable")
	func result(applied: bool, saved: bool, data: Dictionary) -> void:
		if server: return
		var observed: Array = data.modules["test.observation"].state.observed
		var ok := saved
		if phase == "write": ok = ok and applied and observed == ["first"]
		elif step == 0: ok = ok and not applied and observed == ["first"]
		else: ok = ok and applied and observed == ["first","second"]
		if not ok:
			push_error("Module restart reply mismatch")
			get_tree().quit(1)
			return
		if phase == "restart" and step == 0:
			print("PASS: duplicate event rejected after actual server restart")
			step = 1
			record.rpc_id(1,"two","second")
		else:
			print("PASS: module restart phase ",phase)
			get_tree().quit(0)
var endpoint: Endpoint
var started := 0
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var server := false
	var restore := false
	var path := ""
	var phase := "write"
	var port := 27181
	for arg in OS.get_cmdline_user_args():
		if arg == "--probe-server": server = true
		if arg == "--restore": restore = true
		if arg.begins_with("--file="): path = arg.trim_prefix("--file=")
		if arg.begins_with("--phase="): phase = arg.trim_prefix("--phase=")
	endpoint = Endpoint.new()
	endpoint.name = "ModuleProbe"
	root.add_child(endpoint)
	endpoint.server = server
	endpoint.path = path
	endpoint.phase = phase
	endpoint.runtime = Runtime.new("server" if server else "client")
	endpoint.add_child(endpoint.runtime)
	endpoint.runtime.register_module(Module.new())
	if server and restore and not Store.restore(endpoint.runtime,path):
		push_error("Module restore refused")
		quit(1)
		return
	endpoint.runtime.enable_module("test.observation")
	var net := ENetMultiplayerPeer.new()
	if server: net.set_bind_ip("127.0.0.1")
	var error := net.create_server(port,2) if server else net.create_client("127.0.0.1",port)
	if error != OK:
		quit(1)
		return
	endpoint.multiplayer.server_relay = false
	endpoint.multiplayer.multiplayer_peer = net
	if server: print("MODULE_SERVER_READY")
	else:
		endpoint.multiplayer.connected_to_server.connect(func(): endpoint.record.rpc_id(1,"one","first" if phase=="write" else "must-not-append"))
	started = Time.get_ticks_msec()
func _process(_delta: float) -> bool:
	if started > 0 and Time.get_ticks_msec()-started > 25000:
		push_error("Module probe timeout")
		quit(1)
	return false
