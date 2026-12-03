extends SceneTree
const Main = preload("res://main.gd")
const World = preload("res://world.gd")
const Bridge = preload("res://story/chapter1_bridge.gd")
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
	game.ensure_inspection_content()
	var adapter = game.inspection_adapters["chapter1.dialogue"]
	var p: Dictionary = game.world.people.a
	p.x = 17.0
	p.y = 14.0
	var life: String = p.life
	var reply: Dictionary = adapter.open(game.world,"a",life,"kael")
	check(not reply.is_empty(),"registered dialogue opens")
	var session: Dictionary = game.make_dialogue_session("a",reply,"token")
	check(not "kael_token" in session.choices,"E08 choice absent without E06")
	var forced := session.duplicate(true)
	forced.choices.append("kael_token")
	check(adapter.choose(game.world,"a",life,forced,"token","kael_token",0).is_empty() and not p.story.evidence.has("kael_statement"),"domain still rejects E08 without E06")
	p.x = 26.0
	p.y = 14.0
	game.world.wolf.hp = 0
	game.inspect_chapter1("a","kael_token",life)
	p.x = 17.0
	p.y = 14.0
	reply = adapter.open(game.world,"a",life,"kael")
	session = game.make_dialogue_session("a",reply,"token")
	check("kael_token" in session.choices,"E06 enables existing statement choice")
	var before: Dictionary = game.world.duplicate(true)
	check(adapter.choose(game.world,"a",life,session,"forged","kael_token",0).is_empty() and game.world==before,"forged session rejected")
	check(adapter.choose(game.world,"a","old",session,"token","kael_token",0).is_empty() and game.world==before,"stale request life rejected")
	check(adapter.choose(game.world,"b",game.world.people.b.life,session,"token","kael_token",0).is_empty() and game.world==before,"other actor session rejected")
	check(adapter.choose(game.world,"a",life,session,"token","kael_token",session.expires_at+1).is_empty(),"expired session rejected")
	p.x = 10.0
	check(adapter.choose(game.world,"a",life,session,"token","kael_token",0).is_empty(),"dialogue distance rechecked")
	p.x = 17.0
	game.inspection_runtime.disable_module("chapter1.dialogue")
	check(adapter.open(game.world,"a",life,"kael").is_empty() and adapter.choose(game.world,"a",life,session,"token","kael_token",0).is_empty(),"disabled dialogue blocks open and existing choice")
	game.inspection_runtime.enable_module("chapter1.dialogue")
	var legacy := game.world.duplicate(true)
	var expected := Bridge.talk(legacy,"a","kael","kael_token","kael")
	reply = adapter.choose(game.world,"a",life,session,"token","kael_token",0)
	check(reply==expected and game.world==legacy,"E08 delegates exact legacy statement and state")
	check(p.story.evidence.kael_statement.fact.contains("진술") and p.story.evidence.kael_statement.inference.contains("독립 물증"),"statement remains attributed not independent fact")
	before = game.world.duplicate(true)
	adapter.choose(game.world,"a",life,session,"token","kael_token",0)
	check(game.world==before,"repeated statement adds no evidence or event")
	var path := Paths.path("dialogue.json")
	check(World.save_world(game.world,path),"dialogue state saves with v23")
	var restored := World.load_world(path,false)
	check(restored.version==23 and restored.people.a.story.evidence.has("kael_statement"),"E08 restored from unchanged store")
	World.die(game.world,"a","fixture")
	World.born(game.world,"a","Successor")
	check(adapter.choose(game.world,"a",game.world.people.a.life,session,"token","kael_token",0).is_empty() and not game.world.people.a.has("story"),"old session cannot populate successor")
	game.free()
	for suffix in ["",".bak",".tmp"]:
		if FileAccess.file_exists(path+suffix): DirAccess.remove_absolute(path+suffix)
	quit(1 if failures else 0)
