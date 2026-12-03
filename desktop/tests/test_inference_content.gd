extends SceneTree
const Main = preload("res://main.gd")
const World = preload("res://world.gd")
const Bridge = preload("res://story/chapter1_bridge.gd")
const Clues = preload("res://story/chapter1_investigation.gd")
const Paths = preload("res://tests/fixtures/test_paths.gd")
var failures := 0
func check(ok: bool,label: String) -> void:
	if ok: print("PASS: ",label)
	else:
		failures += 1
		push_error(label)
func _initialize() -> void:
	var game := Main.new()
	game.mode = "server"
	game.world = World.fresh()
	World.born(game.world,"a","A")
	World.born(game.world,"b","B")
	game.peers = {1:"a",2:"b"}
	game.ensure_inspection_content()
	var life: String = game.world.people.a.life
	check(not game.reconstruct_registered("a","E05","E07",life).accepted,"unowned evidence cannot infer")
	game.world.wolf.hp = 0
	for id in ["chapel_traces","kael_token","device_log","device_key"]:
		game.world.people.a.x = Clues.EVIDENCE[id].x
		game.world.people.a.y = Clues.EVIDENCE[id].y
		game.inspect_chapter1("a",id,life)
	var p: Dictionary = game.world.people.a
	p.x = 17.0
	p.y = 14.0
	var dialogue = game.inspection_adapters["chapter1.dialogue"]
	var reply: Dictionary = dialogue.open(game.world,"a",life,"kael")
	var session := game.make_dialogue_session("a",reply,"token")
	dialogue.choose(game.world,"a",life,session,"token","kael_token",0)
	var before: Dictionary = game.world.duplicate(true)
	check(not game.reconstruct_registered("a","E05","E07","old").accepted and game.world==before,"old life inference rejected")
	check(not game.reconstruct_registered("b","E05","E07",life).accepted and game.world==before,"other actor life cannot infer")
	game.inspection_runtime.disable_module("chapter1.inferences")
	check(not game.reconstruct_registered("a","E05","E07",life).accepted and game.world==before,"disabled inference rejects without mutation")
	p.x = 12.0
	p.y = 4.5
	reply = dialogue.open(game.world,"a",life,"sera")
	check(not reply.choices.any(func(item): return String(item.id).begins_with("verify_")),"disabled inference removes Sera review choices")
	game.inspection_runtime.enable_module("chapter1.inferences")
	reply = dialogue.open(game.world,"a",life,"sera")
	session = game.make_dialogue_session("a",reply,"review")
	check("verify_I03" in session.choices,"reactivated inference restores Sera choices")
	game.inspection_runtime.disable_module("chapter1.inferences")
	check(dialogue.choose(game.world,"a",life,session,"review","verify_I03",0).is_empty(),"previous Sera choice cannot bypass disabled module")
	game.inspection_runtime.enable_module("chapter1.inferences")
	var reviewed := game.world.duplicate(true)
	var reviewed_reply: Dictionary = dialogue.choose(reviewed,"a",life,session,"review","verify_I03",0)
	check(not reviewed_reply.is_empty() and reviewed.people.a.story.chapter1.inferences.get("I03","")=="verified","registered Sera review uses existing verification")
	var reviewed_before := reviewed.duplicate(true)
	dialogue.choose(reviewed,"a",life,session,"review","verify_I03",0)
	check(reviewed==reviewed_before,"repeated Sera review preserves state")
	for row in [["E05","E07","I03"],["E06","E08","I04"],["E07","E13","I07"]]:
		var legacy := game.world.duplicate(true)
		var expected := Bridge.reconstruct(legacy,"a",row[0],row[1])
		var result := game.reconstruct_registered("a",row[0],row[1],life)
		check(result==expected and game.world==legacy and result.accepted,row[2]+" exact board parity")
		before = game.world.duplicate(true)
		check(not game.reconstruct_registered("a",row[1],row[0],life).accepted and game.world==before,row[2]+" reverse duplicate no-op")
	check(not p.story.chapter1.chapter_completed and not p.story.chapter1.identity_confirmed,"ending and identity remain locked")
	check(not game.reconstruct_registered("a","E01","E04",life).accepted,"unimplemented inference not unlocked")
	var path := Paths.path("inferences.json")
	check(World.save_world(game.world,path),"inferences save v23")
	var loaded := World.load_world(path,false)
	check(loaded.people.a.story.chapter1.inferences.size()==3,"three inferred relations restore")
	World.die(game.world,"a","fixture")
	World.born(game.world,"a","Next")
	before = game.world.duplicate(true)
	check(not game.evaluate_chapter1_reconstruct_request(1,"E05","E07",1,1000,life).accepted and game.world==before,"delayed peer request cannot mutate successor")
	game.free()
	for suffix in ["",".bak",".tmp"]:
		if FileAccess.file_exists(path+suffix): DirAccess.remove_absolute(path+suffix)
	quit(1 if failures else 0)
