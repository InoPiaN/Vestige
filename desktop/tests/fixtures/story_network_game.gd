extends "res://tests/fixtures/record_network_game.gd"
## Only test runner loads this class. Production never imports synthetic definitions.
var fail_story_save := false
func story_entries() -> Array: return preload("res://tests/fixtures/story_game_fixture.gd").entries()
func story_test_mode() -> bool: return true
func story_writer(candidate: Dictionary,path: String) -> bool:
	if fail_story_save: return false
	return Rules.save_world(candidate,path)
@rpc("any_peer","call_remote","reliable")
func fixture_diary() -> void:
	var peer := multiplayer.get_remote_sender_id()
	if mode != "server" or not peers.has(peer): return
	world.people[peers[peer]].x = 16.0
	world.people[peers[peer]].y = 7.0
	send_snapshot(peer)
