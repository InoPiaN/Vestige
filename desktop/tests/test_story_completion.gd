extends SceneTree
const Gate = preload("res://story/story_completion_contract.gd")
const A = preload("res://story/story_progress_content.gd")
const B = preload("res://content/content_binding.gd")
const F = preload("res://tests/fixtures/story_progress_fixture.gd")
const C = preload("res://story/main_story_catalog.gd")
var failures := 0
func check(ok: bool, label: String) -> void:
	if ok: print("PASS: ",label)
	else:
		failures += 1
		push_error(label)
func _initialize() -> void:
	var w := {"people":{"a":{"life":"one"},"b":{"life":"two"}}}
	for synthetic in [true,false]:
		var d := F.definition()
		# Test-only simulation of an approved production definition; never assembled in game.
		d.test_only = synthetic
		var a = A.new(d)
		var b := B.build([a.definition()],{d.id:a},"single",true)
		check(not Gate.hub_eligibility(a,b.runtime,w,"a","one").eligible,"inactive hub denied " + str(synthetic))
		b.runtime.enable_module(d.id)
		check(not Gate.hub_eligibility(a,b.runtime,w,"a","one").eligible,"incomplete hub denied " + str(synthetic))
		a.submit(b.runtime,w,"a","one","one","test.progress.start","test.progress.left")
		a.submit(b.runtime,w,"a","one","two","test.progress.finish")
		a.submit(b.runtime,w,"a","one","three","test.progress.end")
		var result := Gate.hub_eligibility(a,b.runtime,w,"a","one")
		check(result.eligible == not synthetic,"completion eligibility excludes synthetic " + str(synthetic))
		check(result.carryover.is_empty(),"completion transfers no assets " + str(synthetic))
		check(not Gate.hub_eligibility(a,b.runtime,w,"b","two").eligible,"other player completion cannot unlock hub " + str(synthetic))
		w.people.a.life = "new"
		check(not Gate.hub_eligibility(a,b.runtime,w,"a","one").eligible,"old life cannot unlock hub " + str(synthetic))
		w.people.a.life = "one"
		b.runtime.shutdown()
		b.runtime.free()
	var d := C.definition()
	var a = A.new(d)
	var b := B.build([a.definition()],{d.id:a},"single")
	b.runtime.enable_module(d.id)
	check(not Gate.hub_eligibility(a,b.runtime,w,"a","one").eligible,"real blocked catalog cannot unlock multiplayer")
	check(Gate.carryover_candidates() == {"status":"proposal","records":[],"titles":[],"npc_reactions":[]},"carryover categories are empty proposals only")
	b.runtime.shutdown()
	b.runtime.free()
	quit(1 if failures else 0)
