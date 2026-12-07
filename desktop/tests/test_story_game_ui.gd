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
	game.save_path = Paths.path("p7-ui.json")
	game.world.people.local.offline = false
	game.world.people.local.x = 16.0
	game.world.people.local.y = 7.0
	game.open_chapter1_notebook()
	check(game.panel.visible and game.panel_text.text.contains("테스트 이야기") and game.panel_text.text.contains("일기를 확인하세요"),"existing N notebook shows current story and available objective")
	check(game.panel_text.text.contains("자료 보존 의뢰"),"N preserves P5 guidance")
	check(not game.panel_text.text.contains("test.progress") and not game.panel_text.text.contains("자료를 재열람하세요"),"notebook hides technical IDs and future goals")
	game.inspect_chapter1("local","last_promise",game.world.people.local.life)
	game.open_chapter1_notebook()
	check(game.panel_text.text.contains("완료 · 일기 확인") and game.panel_text.text.contains("기록을 검토하세요"),"notebook updates only after successful game transaction")
	var own: Array = game.story_view_for("local")
	game.mode = "client"
	game.world.story_view = own
	game.world.erase("story_archive")
	game.open_chapter1_notebook()
	check(game.panel_text.text.contains("완료 · 일기 확인"),"client notebook consumes sanitized server projection")
	var real = preload("res://main.gd").new()
	real.mode = "single"
	real.world = game.world.duplicate(true)
	check(real.StoryGame.notebook(real.story_view_for("local")).contains("현재 안내할 수 있는 이야기가 없습니다"),"production blocked catalog shows neutral guidance")
	real.free()
	game.mode = "menu"
	game.queue_free()
	await process_frame
	quit(1 if failures else 0)
