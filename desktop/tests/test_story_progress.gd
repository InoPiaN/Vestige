extends SceneTree
const C = preload("res://story/main_story_contract.gd")
const D = preload("res://story/main_story_director.gd")
const A = preload("res://story/story_progress_content.gd")
const F = preload("res://tests/fixtures/story_progress_fixture.gd")
const B = preload("res://content/content_binding.gd")
const Store = preload("res://core/module_store.gd")
const Paths = preload("res://tests/fixtures/test_paths.gd")
var failures := 0
func check(ok: bool, label: String) -> void:
	if ok: print("PASS: ",label)
	else:
		failures += 1
		push_error(label)
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var d := F.definition()
	var s := C.initial_state(d)
	check(C.valid_definition(d) and not C.project(d,s).complete,"graph registration and initial progress")
	for kind in ["duplicate","reference","cycle","future","choice","empty"]:
		var bad := d.duplicate(true)
		match kind:
			"duplicate": bad.scenes.append(bad.scenes[0])
			"reference": bad.chapters[0].required = ["test.progress.missing"]
			"cycle": bad.scenes[0].requires = ["test.progress.finish"]
			"future": bad.scenes[0].requires = ["test.progress.end"]
			"choice": bad.scenes[1].when["test.progress.start"] = "test.progress.invalid"
			"empty": bad.chapters = []
		check(not C.valid_definition(bad),"reject graph " + kind)
	check(not D.apply_event(d,s,"test.progress.finish").accepted,"prerequisite denied")
	check(not D.apply_event(d,s,"test.progress.end").accepted,"future chapter denied")
	check(not D.apply_event(d,s,"test.progress.start").accepted,"choice mandatory")
	check(not D.apply_event(d,s,"test.progress.unknown").accepted,"unknown scene denied")
	var before := s.duplicate(true)
	s = D.apply_event(d,s,"test.progress.start","test.progress.right").state
	check(before.events.is_empty(),"director leaves caller state unchanged")
	check(not D.apply_event(d,s,"test.progress.start","test.progress.left").accepted,"duplicate and choice rewriting denied")
	check(not D.apply_event(d,s,"test.progress.optional").accepted,"incompatible choice branch denied")
	s = D.apply_event(d,s,"test.progress.finish").state
	check(C.project(d,s).chapter_index == 1,"chapter completion transitions")
	s = D.apply_event(d,s,"test.progress.end").state
	check(C.project(d,s).complete,"terminal approved scene completes story")
	check(not D.apply_event(d,s,"test.progress.optional").accepted,"completed story immutable")
	var bad_state := s.duplicate(true)
	bad_state.events.reverse()
	check(C.project(d,bad_state).is_empty(),"restore rejects forged event order")
	bad_state = s.duplicate(true)
	bad_state.schema_version = 1
	check(C.project(d,bad_state).is_empty(),"legacy state rejected without migration")
	var blocked := d.duplicate(true)
	blocked.scenes[0].status = "placeholder"
	check(not D.apply_event(blocked,C.initial_state(blocked),"test.progress.start","test.progress.left").accepted,"placeholder cannot complete")
	var left := D.apply_event(d,C.initial_state(d),"test.progress.start","test.progress.left").state as Dictionary
	check(D.apply_event(d,left,"test.progress.optional").accepted,"matching branch executes optional scene")
	var conflict := d.duplicate(true)
	conflict.chapters[0].required.append("test.progress.optional")
	conflict.scenes[2].when = {"test.progress.start":"test.progress.right"}
	check(not C.valid_definition(conflict),"contradictory mandatory branches rejected")
	var changed := d.duplicate(true)
	changed.version = 2
	check(C.project(changed,s).is_empty(),"definition version drift preserves old save by rejection")
	var malformed := s.duplicate(true)
	malformed.events.append({"scene":"test.progress.end","choice":""})
	check(C.project(d,malformed).is_empty(),"forged duplicate completion rejected on restore")
	var a = A.new(d)
	check(not B.build([a.definition()],{d.id:a},"single").accepted,"test stories blocked in production registration")
	var bound := B.build([a.definition()],{d.id:a},"single",true)
	check(bound.accepted,"existing registry binding accepts story adapter")
	var r = bound.runtime
	var w := {"people":{"a":{"life":"one"},"b":{"life":"two"}}}
	check(not a.submit(r,w,"a","one","r1","test.progress.start","test.progress.left"),"inactive story denied")
	r.enable_module(d.id)
	check(not a.submit(r,w,"a","two","r1","test.progress.start","test.progress.left"),"forged life denied")
	check(a.submit(r,w,"a","one","r1","test.progress.start","test.progress.left"),"authenticated life event committed")
	check(not a.submit(r,w,"a","one","r1","test.progress.finish"),"duplicate request receipt denied")
	check(a.progress(r,w,"b","two").events.is_empty(),"other player state isolated")
	check(a.progress(r,w,"b","one").is_empty(),"cross player read denied")
	r.disable_module(d.id)
	var snapshot: Dictionary = r.snapshot()
	check(not a.submit(r,w,"a","one","r2","test.progress.finish") and r.snapshot() == snapshot,"disable preserves state and blocks mutation")
	r.enable_module(d.id)
	check(a.progress(r,w,"a","one").events.size() == 1,"reenable preserves progress")
	w.people.a.life = "reborn"
	check(not a.submit(r,w,"a","one","late","test.progress.finish"),"late previous life event denied")
	check(a.progress(r,w,"a","reborn").events.is_empty(),"new life starts isolated")
	var path := Paths.path("p6_story.json")
	check(Store.save(r,path),"module store checkpoints synthetic story")
	var a2 = A.new(d)
	var b2 := B.build([a2.definition()],{d.id:a2},"single",true)
	check(Store.restore(b2.runtime,path),"module store restores validated graph progress")
	b2.runtime.enable_module(d.id)
	w.people.a.life = "one"
	check(a2.progress(b2.runtime,w,"a","one").events.size() == 1,"reconnect current life retains progress")
	check(not Store.save(r,path + "/missing/save.json"),"save failure reports failure")
	check(r.snapshot() == snapshot,"failed save does not mutate memory")
	var expanded: Dictionary = JSON.parse_string(JSON.stringify(d).replace("test.progress","test.expansion"))
	expanded.version = 1
	var extra = A.new(expanded)
	var first = A.new(d)
	var pair := B.build([first.definition(),extra.definition()],{d.id:first,expanded.id:extra},"single",true)
	check(pair.accepted,"second story registers using data only")
	pair.runtime.enable_module(d.id)
	pair.runtime.enable_module(expanded.id)
	check(first.submit(pair.runtime,w,"a","one","shared","test.progress.start","test.progress.left"),"first registered story accepts event")
	check(extra.progress(pair.runtime,w,"a","one").events.is_empty(),"multiple story state isolated")
	check(extra.submit(pair.runtime,w,"a","one","shared","test.expansion.start","test.expansion.right"),"receipt IDs scoped per registered story")
	pair.runtime.disable_module(d.id)
	check(extra.submit(pair.runtime,w,"a","one","next","test.expansion.finish"),"disabled story does not block another story")
	pair.runtime.shutdown()
	pair.runtime.free()
	var client = A.new(d)
	var cb := B.build([client.definition()],{d.id:client},"client",true)
	cb.runtime.enable_module(d.id)
	check(not client.submit(cb.runtime,w,"a","one","client","test.progress.start","test.progress.left"),"client authority denied")
	for runtime in [r,b2.runtime,cb.runtime]:
		runtime.shutdown()
		runtime.free()
	quit(1 if failures else 0)
