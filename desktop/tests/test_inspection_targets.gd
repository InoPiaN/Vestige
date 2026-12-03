extends SceneTree
const Targets = preload("res://content/inspection_targets.gd")
const Binding = preload("res://content/content_binding.gd")
const Diary = preload("res://story/chapter1_diary_content.gd")
const Synthetic = preload("res://tests/fixtures/synthetic_interaction_content.gd")
const World = preload("res://world.gd")
var failures := 0
func check(ok: bool,label: String) -> void:
	if ok: print("PASS: ",label)
	else:
		failures += 1
		push_error(label)
func _initialize() -> void:
	var adapters := {Diary.ID:Diary.new(),"test.interaction":Synthetic.new()}
	var bound: Dictionary = Binding.build([Diary.definition(),Synthetic.definition()],adapters,"single",true)
	var diary := Diary.target_definition()
	var fixture := diary.duplicate(true)
	fixture.id = "fixture"
	fixture.owner = "test.interaction"
	fixture.adapter = "test.interaction_adapter"
	fixture.source = "synthetic"
	fixture.priority = 200
	var valid := Targets.validate(bound.registry,[diary,fixture],adapters)
	check(valid.accepted and valid.targets.size()==2,"two targets validate against existing registry")
	check(not Targets.validate(bound.registry,[diary,diary],adapters).accepted,"duplicate target batch rejected")
	for field in ["owner","adapter","source","radius","x","priority","precondition"]:
		var bad := diary.duplicate(true)
		match field:
			"radius": bad.radius = 0
			"x": bad.x = NAN
			"priority": bad.priority = "high"
			_: bad[field] = ""
		check(not Targets.validate(bound.registry,[bad],adapters).accepted,"invalid target " + field)
	diary.x = 99
	check(valid.targets.last_promise.x==16.0,"target input copied")
	var w := World.fresh()
	World.born(w,"a","A")
	w.people.a.x = 16.0
	w.people.a.y = 7.0
	var life: String = w.people.a.life
	var before := w.duplicate(true)
	var candidate := Targets.candidate(valid.targets,adapters,w,"a")
	check(candidate.target_id=="fixture" and not candidate.can_collect,"disabled priority target reserves interaction")
	check(not Targets.execute(valid.targets,adapters,w,"a",life,"fixture").recorded and w==before,"disabled target cannot execute")
	bound.runtime.enable_module("test.interaction")
	check(Targets.candidate(valid.targets,adapters,w,"a").can_collect,"active synthetic target available")
	check(Targets.execute(valid.targets,adapters,w,"a",life,"fixture").recorded,"synthetic target executes same routing")
	check(not w.people.a.has("story"),"synthetic target does not collect diary at overlap")
	valid.targets.fixture.priority = 100
	check(Targets.candidate(valid.targets,adapters,w,"a").target_id=="fixture","equal priority sorted by ID")
	valid.targets.fixture.priority = 50
	check(Targets.candidate(valid.targets,adapters,w,"a").target_id=="fixture","active target preferred over disabled higher priority")
	bound.runtime.enable_module(Diary.ID)
	check(Targets.execute(valid.targets,adapters,w,"a",life,"last_promise").recorded,"registered diary routes existing logic")
	before = w.duplicate(true)
	check(not Targets.execute(valid.targets,adapters,w,"a",life,"unknown").recorded and w==before,"unregistered target rejected without mutation")
	check(not Targets.execute(valid.targets,adapters,w,"a","forged","last_promise").recorded and w==before,"target route retains life guard")
	w.people.a.room = "harbor"
	check(Targets.candidate(valid.targets,adapters,w,"a").is_empty() and not Targets.execute(valid.targets,adapters,w,"a",life,"fixture").recorded,"region enforced at projection and execution")
	w.people.a.room = "village"
	w.people.a.x = 9.0
	check(Targets.candidate(valid.targets,adapters,w,"a").is_empty(),"no matching target leaves general interactions available")
	check(not Targets.execute(valid.targets,adapters,w,"a",life,"fixture").recorded,"range rechecked at execution")
	bound.runtime.shutdown()
	bound.runtime.free()
	quit(1 if failures else 0)
