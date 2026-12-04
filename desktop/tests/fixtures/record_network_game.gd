extends "res://main.gd"
## Fixture-only movement and snapshot controls; never used by production scene.
func _ready() -> void: build_ui()
@rpc("any_peer","call_remote","reliable")
func fixture_place(station: String) -> void:
	var peer:=multiplayer.get_remote_sender_id()
	if mode!="server" or not peers.has(peer): return
	var at:=RecordEpisode.Data.point(station)
	if at.is_empty(): return
	var actor: String=peers[peer]
	world.people[actor].x=at.x;world.people[actor].y=at.y
	record_sessions.erase(actor)
	send_snapshot(peer)
@rpc("any_peer","call_remote","reliable")
func fixture_sync() -> void:
	var peer:=multiplayer.get_remote_sender_id()
	if mode=="server" and peers.has(peer): send_snapshot(peer)
@rpc("any_peer","call_remote","reliable")
func fixture_reborn() -> void:
	var peer:=multiplayer.get_remote_sender_id()
	if mode!="server" or not peers.has(peer): return
	var actor: String=peers[peer]
	Rules.die(world,actor,"synthetic");Rules.born(world,actor,"Successor")
	world.people[actor].offline=false
	record_sessions.erase(actor)
	checkpoint_current();send_snapshot(peer)
