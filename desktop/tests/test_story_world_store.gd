extends SceneTree
const World = preload("res://world.gd")
const Archive = preload("res://story/story_archive.gd")
const Game = preload("res://story/story_game_integration.gd")
const Fixture = preload("res://tests/fixtures/story_game_fixture.gd")
const Paths = preload("res://tests/fixtures/test_paths.gd")
var failures := 0
func check(ok: bool,label: String) -> void:
	if ok: print("PASS: ",label)
	else:
		failures += 1
		push_error(label)
func _initialize() -> void:
	var w := World.fresh()
	World.born(w,"a","Fixture")
	w.people.a.offline = false
	var life: String = w.people.a.life
	var entries := Fixture.entries()
	var path := Paths.path("story-game-world.json")
	check(World.save_world(w,path),"old v23 without story archive saves")
	var previous := FileAccess.get_file_as_string(path)
	var result := Game.prepare(w,entries,"single","a",life,"investigation","last_promise",true)
	check(result.accepted and result.changed and not w.has("story_archive"),"prepared event not committed before save")
	var candidate := w.duplicate(true)
	candidate.story_archive = result.archive
	var before := w.duplicate(true)
	check(not Archive.commit(w,candidate,path,func(_w,_p):return false) and w == before and FileAccess.get_file_as_string(path) == previous,"failed writer preserves all memory and file")
	DirAccess.make_dir_absolute(path + ".tmp")
	check(not Archive.commit(w,candidate,path,World.save_world) and w == before,"real staging failure rolls back story")
	DirAccess.remove_absolute(path + ".tmp")
	check(Archive.commit(w,candidate,path,World.save_world),"whole v23 world commits story atomically")
	var loaded := World.load_world(path,false)
	check(loaded.version == 23 and loaded.story_archive == JSON.parse_string(JSON.stringify(result.archive)),"normal game loader restores archive")
	var bound := Game.open(loaded,entries,"single",true)
	check(bound.accepted,"runtime reconstructs from actual game save")
	Game.close(bound)
	check(not Archive.commit(w,candidate,path,World.save_world),"stale candidate cannot overwrite revision")
	result = Game.prepare(w,entries,"single","a",life,"investigation","last_promise",true)
	check(result.accepted and not result.changed,"duplicate completed action changes no progress")
	check(not Game.prepare(w,entries,"client","a",life,"investigation","last_promise",true).accepted,"client cannot prepare completion")
	check(not Game.prepare(w,entries,"single","a","forged","investigation","last_promise",true).accepted,"forged life cannot prepare completion")
	w.people.a.alive = false
	check(not Game.prepare(w,entries,"single","a",life,"evidence","review",true).accepted,"dead actor cannot advance")
	w.people.a.alive = true
	w.people.a.life = "new-life"
	check(not Game.prepare(w,entries,"single","a",life,"evidence","review",true).accepted,"old life late event rejected")
	result = Game.prepare(w,entries,"single","a","new-life","investigation","last_promise",true)
	check(result.changed and result.archive.snapshot.modules["test.progress"].state.people.a.size() == 2,"new life isolated and old progress retained")
	var bad := loaded.duplicate(true)
	bad.story_archive.schema = 99
	check(not World.Store.valid(bad),"future story archive rejected before load repair")
	bad = loaded.duplicate(true)
	bad.story_archive.snapshot.modules["test.progress"].state.people.a[life].events.append({"scene":"test.progress.start","choice":"test.progress.right"})
	check(not World.Store.valid(bad),"duplicate event corrupt save rejected")
	var altered := entries.duplicate(true)
	altered[0].definition.version = 2
	check(not Game.open(loaded,altered,"single",true).accepted,"content version mismatch preserves saved progress")
	check(not Game.open(loaded,entries,"single",false).accepted,"test definition cannot enter actual game mode")
	var snapshot := loaded.duplicate(true)
	Archive.redact(snapshot)
	check(not snapshot.has("story_archive"),"raw archive removed before network transmission")
	var backup := World.Store.read(path + ".bak")
	var file := FileAccess.open(path,FileAccess.WRITE)
	file.store_string("{broken}")
	file.close()
	loaded = World.load_world(path,false)
	check(not loaded.is_empty() and loaded.get("story_archive",{}) == backup.get("story_archive",{}),"whole-state backup recovery keeps story and world consistent")
	quit(1 if failures else 0)
