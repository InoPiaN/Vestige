extends SceneTree
const Main = preload("res://tests/fixtures/story_network_game.gd")
const World = preload("res://world.gd")
const Paths = preload("res://tests/fixtures/test_paths.gd")
var failures := 0
func check(ok: bool,label: String) -> void:
	if ok: print("PASS: ",label)
	else:
		failures += 1
		push_error(label)
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var game = Main.new()
	root.add_child(game)
	game.set_physics_process(false)
	game.mode = "single"
	game.world = World.fresh()
	World.born(game.world,"local","Fixture")
	game.me = "local"
	game.world.people.local.offline = false
	game.world.people.local.x = 16.0
	game.world.people.local.y = 7.0
	game.save_path = Paths.path("story-action.json")
	var life: String = game.world.people.local.life
	check(game.checkpoint_current(),"actual game checkpoint accepts legacy world")
	var before: Dictionary = game.world.duplicate(true)
	game.fail_story_save = true
	var result: Dictionary = game.inspect_chapter1("local","last_promise",life)
	check(not result.recorded and game.world == before,"actual E inspection rolls back evidence and story together on save failure")
	game.fail_story_save = false
	check(not game.inspect_chapter1("local","last_promise","stale").recorded,"actual inspection rejects stale life")
	game.world.people.local.x = 1.0
	check(not game.inspect_chapter1("local","last_promise",life).recorded and not game.world.has("story_archive"),"actual distance gate prevents forged completion")
	game.world.people.local.x = 16.0
	check(game.inspect_chapter1("local","last_promise",life).recorded,"verified E inspection atomically advances mapped synthetic story")
	var saved: Dictionary = World.load_world(game.save_path,false)
	check(saved.story_archive.revision == 1 and game.Chapter1Investigation.has_evidence(saved.people.local,"last_promise"),"actual game file restores evidence and story together")
	before = game.world.duplicate(true)
	check(not game.inspect_chapter1("local","last_promise",life).recorded and before == game.world,"repeat E cannot duplicate scene or evidence")
	check(game.checkpoint_current() and World.Store.read(game.save_path).story_archive == JSON.parse_string(JSON.stringify(game.world.story_archive)),"normal autosave retains story progress")
	game.world.wolf.hp = 0
	for target in ["chapel_traces","kael_token","device_log"]:
		var at: Dictionary = game.Chapter1Investigation.EVIDENCE[target]
		game.world.people.local.x = at.x
		game.world.people.local.y = at.y
		game.inspect_chapter1("local",target,life)
	game.world.people.local.x = 17.0
	game.world.people.local.y = 14.0
	var dialogue = game.inspection_adapters["chapter1.dialogue"]
	var reply: Dictionary = dialogue.open(game.world,"local",life,"kael")
	var session: Dictionary = game.make_dialogue_session("local",reply,"token")
	check(game.choose_registered_dialogue("local",life,session,"fake","kael_token",0).is_empty(),"mapped dialogue rejects forged session")
	game.fail_story_save = true
	before = game.world.duplicate(true)
	check(game.choose_registered_dialogue("local",life,session,"token","kael_token",0).is_empty() and game.world == before,"mapped dialogue rolls back statement and branch on save failure")
	game.fail_story_save = false
	check(not game.choose_registered_dialogue("local",life,session,"token","kael_token",0).is_empty(),"verified NPC dialogue advances mapped optional scene")
	before = game.world.duplicate(true)
	check(not game.choose_registered_dialogue("local",life,session,"token","kael_token",0).is_empty() and game.world == before,"completed unchanged dialogue remains readable without duplicate progression")
	game.fail_story_save = true
	before = game.world.duplicate(true)
	check(not game.reconstruct_registered("local","E05","E07",life).accepted and game.world == before,"evidence inference rolls back with failed story save")
	game.fail_story_save = false
	check(game.reconstruct_registered("local","E07","E05",life).accepted,"verified evidence pair advances registered scene")
	for step in [["accept","sera"],["enter","house"],["list","house"],["discover","house"],["recall","bran"],["report","sera"],["permit","sera"],["transfer","house"]]:
		var at: Dictionary = game.RecordEpisode.Data.point(step[1])
		game.world.people.local.x = at.x
		game.world.people.local.y = at.y
		var opened: Dictionary = game.record_open_authority("local",life)
		game.record_choose_authority("local",life,opened.token,step[0])
	var sera: Dictionary = game.RecordEpisode.Data.point("sera")
	game.world.people.local.x = sera.x
	game.world.people.local.y = sera.y
	var opened: Dictionary = game.record_open_authority("local",life)
	game.fail_story_save = true
	before = game.world.duplicate(true)
	game.record_choose_authority("local",life,opened.token,"review")
	check(game.world == before,"record review does not commit story on failed save")
	game.fail_story_save = false
	opened = game.record_open_authority("local",life)
	game.record_choose_authority("local",life,opened.token,"review")
	check(game.story_view_for("local")[0].notice.contains("마쳤습니다"),"authorized record reread completes synthetic story through real game")
	check(not FileAccess.get_file_as_string(game.save_path).contains("둘 다 지키려는 게"),"story save never copies private Bran recollection")
	var production = preload("res://main.gd").new()
	check(not production.story_test_mode() and production.story_entries()[0].routes.is_empty(),"production assembly exposes no synthetic or unapproved route")
	production.free()
	game.queue_free()
	await process_frame
	quit(1 if failures else 0)
