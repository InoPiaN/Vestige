extends SceneTree
const Policy = preload("res://story/story_admission.gd")
const Main = preload("res://main.gd")
const World = preload("res://world.gd")
const Fixture = preload("res://tests/fixtures/story_game_fixture.gd")
var failures := 0
func check(ok: bool,label: String) -> void:
	if ok: print("PASS: ",label)
	else:
		failures += 1
		push_error(label)
func _initialize() -> void:
	check(Policy.policy(false,true) == "development","editor development ENet remains available")
	check(Policy.policy(true,true) == "product","editor product policy can be exercised explicitly")
	check(Policy.policy(false,false) == "product","exported game fails closed by default")
	check(Policy.server_allows("development","fixture",Callable()),"isolated development policy needs no fake ending")
	check(not Policy.server_allows("product","fixture",Callable()),"product requires server verifier")
	check(not Policy.server_allows("product","fixture",func(_a):return {"complete":true}),"completion dictionary is not accepted as verified authority")
	check(not Policy.server_allows("invalid","fixture",func(_a):return true),"unknown admission policy denied")
	check(Policy.server_allows("product","fixture",func(actor):return actor == "fixture"),"server-owned verifier boundary can grant eligibility")
	check(not Policy.server_allows("product","other",func(actor):return actor == "fixture"),"entitlement scoped to authenticated actor")
	var game = Main.new()
	check(not game.trusted_single_completion("fixture"),"actual product verifier remains disabled without approved issuer")
	var w := World.fresh()
	World.born(w,"local","Fixture")
	check(not Policy.local_complete(w,game.story_entries(),"local",w.people.local.life),"unapproved ending cannot unlock local product entry")
	check(not Policy.local_complete(w,Fixture.entries(),"local",w.people.local.life),"synthetic story refused at local product gate")
	game.free()
	quit(1 if failures else 0)
