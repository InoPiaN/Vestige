extends SceneTree
const World = preload("res://world.gd")
const Game = preload("res://story/story_game_integration.gd")
const Archive = preload("res://story/story_archive.gd")
const Fixture = preload("res://tests/fixtures/story_game_fixture.gd")
var failures := 0
func check(ok: bool,label: String) -> void:
	if ok: print("PASS: ",label)
	else:
		failures += 1
		push_error(label)
func _initialize() -> void:
	var w := World.fresh()
	World.born(w,"a","First")
	World.born(w,"b","Other")
	w.people.a.offline = false
	var life: String = w.people.a.life
	var e := Fixture.entries()
	w.story_archive = Game.prepare(w,e,"server","a",life,"investigation","last_promise",true).archive
	var mine := Game.view(w,e,"server","a",life,true)
	check(mine[0].completed == ["일기 확인"],"own completed actions projected")
	var other := Game.view(w,e,"server","b",w.people.b.life,true)
	check(other[0].completed.is_empty(),"other actor completion private")
	check(Game.view(w,e,"server","b",life,true).is_empty(),"forged life projection denied")
	check(not JSON.stringify(mine).contains("test.progress"),"technical identifiers excluded from projection")
	e[0].presentation.knowledge = {"test.progress.start":["Synthetic known fact"],"test.progress.end":["UNSEEN_CANARY"]}
	mine = Game.view(w,e,"server","a",life,true)
	check(mine[0].knowledge == ["Synthetic known fact"] and not JSON.stringify(mine).contains("UNSEEN_CANARY"),"knowledge only from completed registered actions")
	e[0].enabled = false
	mine = Game.view(w,e,"server","a",life,true)
	check(mine[0].objectives.is_empty() and mine[0].completed.size() == 1,"disabled story preserves history without next action")
	check(not Game.prepare(w,e,"server","a",life,"evidence","review",true).get("changed",false),"disabled story denies advancement")
	var before := w.duplicate(true)
	w.people.a.main_story = {"private":"OLD_SECRET"}
	var snapshot := w.duplicate(true)
	Archive.redact(snapshot)
	check(not snapshot.has("story_archive") and not JSON.stringify(snapshot).contains("OLD_SECRET"),"raw new and legacy main story redacted")
	w = before
	w.people.a.life = "new"
	check(Game.view(w,e,"server","a","new",true)[0].completed.is_empty(),"new life never inherits old story")
	quit(1 if failures else 0)
