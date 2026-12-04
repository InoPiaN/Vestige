extends SceneTree
const Main=preload("res://main.gd")
const Episode=preload("res://story/record_episode.gd")
const Data=preload("res://story/record_episode_data.gd")
const Archive=preload("res://features/records/record_archive.gd")
const Paths=preload("res://tests/fixtures/test_paths.gd")
var failures:=0
func check(ok: bool,label: String) -> void:
	if ok: print("PASS: ",label)
	else:
		failures+=1
		push_error(label)
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var game:=Main.new();root.add_child(game);game.set_physics_process(false)
	game.save_path=Paths.path("episode-ui.json");game.start_single()
	var actor: String=game.me;var life: String=game.world.people[actor].life
	var events: Array=game.world.people[actor].events.duplicate(true)
	for step in [["accept","sera"],["enter","house"],["list","house"],["discover","house"],["recall","bran"],["share","sera"],["report","sera"],["permit","sera"],["transfer","house"],["review","sera"],["observe","sera"]]:
		var at:=Data.point(step[1]);game.world.people[actor].x=at.x;game.world.people[actor].y=at.y;game.refresh()
		if step[0]=="observe":
			game.choose_record_episode(step[0])
		else:
			if step[1]=="house": game.interact()
			elif step[0]=="accept":
				game.start_chapter1_dialogue()
				events=game.world.people[actor].events.duplicate(true)
				for button in game.dialogue_buttons.get_children():
					if button.text=="빈집 자료 보존 의뢰": button.pressed.emit();break
			else: game.open_record_episode()
			check(not game.local_record_token.is_empty() and game.panel.visible,"visible episode session "+step[0])
			game.choose_record_episode(step[0])
		if step[0]=="recall": check(game.panel_text.text.contains("둘 다 지키려는 게"),"existing draft recall rendered transiently")
	check(Archive.project(game.world,actor,life).flags.get("observed",false),"UI completes authorized episode")
	check(game.world.people[actor].events==events,"UI never appends private recall to event journal")
	var disk:=FileAccess.get_file_as_string(game.save_path)
	check(not disk.contains("둘 다 지키려는 게") and not disk.contains("서로의 이야기를"),"private draft prose absent from persisted file")
	game.open_chapter1_notebook()
	check(game.panel_text.text.contains("자료 보존 절차 완료") and not game.panel_text.text.contains("둘 다 지키려는 게"),"N shows objective completion not private recall")
	check(game.record_choose_authority(actor,"old_life",game.local_record_token,"observe").is_empty(),"UI transport rejects delayed old life")
	check(game.record_choose_authority(actor,life,"forged","observe").is_empty(),"UI transport rejects forged session")
	game.world.people[actor].x=12;game.world.people[actor].y=4.5
	var reply:=game.record_open_authority(actor,life)
	game.inspection_runtime.disable_module(Data.ID);game.inspection_runtime.enable_module(Data.ID)
	check(game.record_choose_authority(actor,life,reply.token,"review").is_empty(),"disable reenable invalidates issued sessions")
	game.show_record_episode(game.record_open_authority(actor,life))
	var closing_token: String=game.local_record_token
	game.finish_chapter1_dialogue()
	check(not game.record_sessions.has(actor) and game.local_record_token.is_empty() and game.record_choose_authority(actor,life,closing_token,"review").is_empty(),"closing panel revokes transient record session")
	game.mode="menu";game.queue_free();await process_frame
	quit(0 if failures==0 else 1)
