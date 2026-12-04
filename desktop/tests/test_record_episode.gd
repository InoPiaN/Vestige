extends SceneTree
const Episode=preload("res://story/record_episode.gd")
const Data=preload("res://story/record_episode_data.gd")
const Archive=preload("res://features/records/record_archive.gd")
const World=preload("res://world.gd")
var failures:=0
func check(ok: bool,label: String) -> void:
	if ok: print("PASS: ",label)
	else:
		failures+=1
		push_error(label)
func act(e,world: Dictionary,action: String,station: String,witness: bool=false) -> Dictionary:
	var at:=Data.point(station)
	world.people.a.x=at.x
	world.people.a.y=at.y
	return e.prepare(world,"a",world.people.a.life,action,int(Archive.project(world,"a",world.people.a.life).revision),station,witness)
func _initialize() -> void:
	var e:=Episode.new()
	e.bind_authority("single");e.on_enable()
	var w:=World.fresh();World.born(w,"a","Synthetic");World.born(w,"b","Other")
	var original_events: Array=w.people.a.events.duplicate(true)
	var original_journal: Array=w.people.a.journal.duplicate(true)
	check(act(e,w,"enter","house").is_empty(),"unassigned house access denied")
	check(act(e,w,"permit","sera").is_empty(),"unreported official permission denied")
	for step in [["accept","sera"],["enter","house"],["list","house"],["discover","house"],["recall","bran"],["share","sera"],["report","sera"],["permit","sera"],["transfer","house"]]:
		var next:=act(e,w,step[0],step[1])
		check(not next.is_empty(),"episode authorized transition "+step[0])
		if next.is_empty(): quit(1);return
		w.record_archive=next
	var saved:=JSON.stringify(w.record_archive)
	check(not saved.contains(Data.scene("recall")) and not saved.contains("폭풍") and not saved.contains("침묵"),"recollection prose absent from archive")
	check(w.people.a.events==original_events and w.people.a.journal==original_journal,"episode produces no journal or event prose")
	check(act(e,w,"transfer","house").is_empty(),"second transfer denied")
	check(act(e,w,"observe","sera").is_empty(),"observation requires transient witness")
	check(act(e,w,"review","sera").get("review",false),"request opens witnessed reread without persisted session")
	var next:=act(e,w,"observe","sera",true)
	check(not next.is_empty(),"witnessed physical observation allowed")
	w.record_archive=next
	check(Archive.project(w,"a",w.people.a.life).flags.observed,"observation progress saved separately")
	check(Archive.project(w,"b",w.people.b.life).flags.is_empty(),"other player cannot inherit episode")
	check(Archive.project(w,"a","new_life").flags.is_empty(),"new life cannot inherit episode")
	check(not JSON.stringify(w.record_archive).contains("E14"),"technical records never create new evidence ID")
	check(w.record_archive.records.artifacts[Data.ARTIFACT].location==Data.VAULT,"one original remains at approved custodian")
	check(World.Store.valid(w),"complete episode passes existing world save validator")
	for mode in ["no_recall","private"]:
		var other:=World.fresh();World.born(other,"a","Synthetic")
		for step in [["accept","sera"],["enter","house"],["list","house"],["discover","house"]]: other.record_archive=act(e,other,step[0],step[1])
		if mode=="private":
			other.record_archive=act(e,other,"recall","bran")
			other.record_archive=act(e,other,"keep_private","sera")
		other.record_archive=act(e,other,"report","sera")
		check(Archive.project(other,"a",other.people.a.life).flags.get("reported",false),"report independent of sharing: "+mode)
	var at:=Data.point("house")
	check(World.walkable(Vector2(at.x,at.y)),"provisional house target avoids existing solid buildings")
	var travel:=World.fresh();World.born(travel,"walker","Synthetic")
	var reached:=true
	for point in [Vector2(17,9),Vector2(17,4)]:
		while World.pos(travel.people.walker).distance_to(point)>0.01:
			var before:=World.pos(travel.people.walker)
			var delta: Vector2=(point-before).limit_length(0.5)
			World.move(travel,"walker",delta.normalized(),delta.length()/3.2)
			if World.pos(travel.people.walker).distance_to(before+delta)>0.01:
				reached=false;break
		if not reached:break
	check(reached,"real World.move route reaches provisional house from spawn")
	e.on_disable()
	check(act(e,w,"review","sera").is_empty(),"inactive episode rejects new actions")
	quit(0 if failures==0 else 1)
