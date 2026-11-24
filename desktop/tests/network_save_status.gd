extends SceneTree
const World = preload("res://world.gd")
class Probe extends "res://main.gd":
	var failed_notice := false
	var recovered_notice := false
	func message(text: String) -> void:
		print("NOTICE: ", text)
		if text.contains("서버 저장에 실패") or text.contains("서버에 미저장"):
			failed_notice = true
			print("SAVE_FAILURE_RECEIVED")
		if text.contains("서버의 미저장 내용을 저장"):
			recovered_notice = true
			print("SAVE_RECOVERY_RECEIVED")
		super.message(text)
var game: Node
var control := ""
var who := "a"
var sent := false
var ready := false
var verified := false
var exit_on_failure := false
var reconnect := false
var started := 0
func _initialize() -> void: call_deferred("start")
func start() -> void:
	exit_on_failure = "--exit-on-failure" in OS.get_cmdline_user_args()
	reconnect = "--reconnect" in OS.get_cmdline_user_args()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--fixture="):
			var w := World.fresh()
			for letter in ["a", "b", "c"]:
				World.born(w, letter.repeat(48), "Save QA")
				w.people[letter.repeat(48)].x = 16.0
				w.people[letter.repeat(48)].y = 8.0
			var p: Dictionary = w.people["a".repeat(48)]
			p.offline = false
			p.y = 7.0
			preload("res://story/chapter1_bridge.gd").inspect(w, "a".repeat(48), "last_promise")
			quit(0 if World.save_world(w,arg.trim_prefix("--fixture=")) else 1)
			return
		if arg.begins_with("--control="): control = arg.trim_prefix("--control=")
		if arg.begins_with("--who="): who = arg.trim_prefix("--who=")
	game = Probe.new()
	game.name = "Vestige"
	root.add_child(game)
	game.set_physics_process(false)
	game.mode = "connecting"
	var peer := ENetMultiplayerPeer.new()
	if peer.create_client("127.0.0.1",27180) != OK:
		quit(1)
		return
	game.multiplayer.multiplayer_peer = peer
	game.multiplayer.connected_to_server.connect(func(): game.register_player.rpc_id(1,who.repeat(48),"Save QA"))
	started = Time.get_ticks_msec()
func _process(_delta: float) -> bool:
	if game == null: return false
	if Time.get_ticks_msec()-started > 35000:
		push_error("Save notification timeout")
		quit(1)
		return false
	if game.mode != "client": return false
	if not ready:
		var peers: PackedInt32Array = game.multiplayer.get_peers()
		if peers.size() != 1 or not peers.has(1):
			push_error("Client must use server-only transport topology")
			quit(1)
			return false
		ready = true
		print("SAVE_CLIENT_READY")
	if reconnect:
		var records: Dictionary = game.world.people[game.me].get("story", {}).get("evidence", {})
		if records.size() == 1 and game.dialogue_session_token.is_empty() and not game.failed_notice:
			print("PASS: reconnect after concurrent disconnect retains evidence and resets session")
			quit(0)
		else:
			push_error("Reconnect state mismatch")
			quit(1)
		return false
	if exit_on_failure and game.failed_notice and FileAccess.file_exists(control + ".exit-" + who):
		print("PASS: disconnect while save pending ", who)
		quit(0)
		return false
	if who == "a" and not sent and FileAccess.file_exists(control):
		sent = true
		game.command.rpc_id(1,"chapter1_inspect","last_promise")
	if game.failed_notice and game.recovered_notice and not verified:
		var records: Dictionary = game.world.people[game.me].get("story", {}).get("evidence", {})
		if (who == "a" and records.size() != 1) or (who != "a" and not records.is_empty()):
			push_error("Evidence ownership changed during save retry")
			quit(1)
		else:
			print("PASS: network save failure, recovery, and private evidence ",who)
			verified = true
	if verified and FileAccess.file_exists(control + ".exit-" + who): quit(0)
	return false
