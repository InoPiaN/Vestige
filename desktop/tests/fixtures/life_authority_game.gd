extends "res://main.gd"
## Test-only control; never loaded by the production scene.
func _ready() -> void: build_ui()
@rpc("any_peer","call_remote","reliable")
func renew_fixture_life() -> void:
	var peer := multiplayer.get_remote_sender_id()
	if mode != "server" or not peers.has(peer): return
	var actor: String = peers[peer]
	Rules.die(world,actor,"synthetic test")
	Rules.born(world,actor,"Successor")
	world.people[actor].x = 16.0
	world.people[actor].y = 7.0
	checkpoint_current()
	send_snapshot(peer)
