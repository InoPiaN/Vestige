extends SceneTree
const Catalog = preload("res://story/main_story_catalog.gd")
const C = preload("res://story/main_story_contract.gd")
const D = preload("res://story/main_story_director.gd")
const A = preload("res://story/story_progress_content.gd")
const B = preload("res://content/content_binding.gd")
var failures := 0
func check(ok: bool, label: String) -> void:
	if ok: print("PASS: ",label)
	else:
		failures += 1
		push_error(label)
func _initialize() -> void:
	var d := Catalog.definition()
	check(C.valid_definition(d) and d.chapters.size() == 7,"seven-part development catalog valid")
	var original := C.initial_state(d)
	for scene in d.scenes:
		check(not D.apply_event(d,original,scene.id).accepted,"blocked skeleton " + scene.id)
	check(not C.project(d,original).complete and original.events.is_empty(),"placeholder skeleton never auto completes")
	var adapter = A.new(d)
	var bound := B.build([adapter.definition()],{d.id:adapter},"single")
	check(bound.accepted and adapter.definition().definitions.is_empty(),"blocked scene IDs excluded from public registry symbols")
	bound.runtime.shutdown()
	bound.runtime.free()
	# Separate synthetic graph proves all seven transitions. Never changes catalog.
	var fixture := d.duplicate(true)
	fixture.id = "test.seven"
	fixture.test_only = true
	for chapter in fixture.chapters:
		chapter.id = chapter.id.replace("main.progress","test.seven")
		chapter.required[0] = chapter.required[0].replace("main.progress","test.seven")
		chapter.status = "approved"
	for scene in fixture.scenes:
		scene.id = scene.id.replace("main.progress","test.seven")
		scene.chapter = scene.chapter.replace("main.progress","test.seven")
		scene.status = "approved"
	var s := C.initial_state(fixture)
	for index in range(fixture.scenes.size()):
		s = D.apply_event(fixture,s,fixture.scenes[index].id).state
		check(C.project(fixture,s).chapter_index == index + 1,"synthetic chapter transition " + str(index))
	check(C.project(fixture,s).complete,"synthetic seven-part story completion")
	check(Catalog.definition() == d,"synthetic completion cannot unlock development catalog")
	quit(1 if failures else 0)
