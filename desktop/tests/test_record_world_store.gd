extends SceneTree
const World=preload("res://world.gd")
const Archive=preload("res://features/records/record_archive.gd")
const Fixture=preload("res://tests/fixtures/record_fixture.gd")
const Paths=preload("res://tests/fixtures/test_paths.gd")
var failures:=0
func check(ok: bool,label: String) -> void:
	if ok: print("PASS: ",label)
	else:
		failures+=1
		push_error(label)
func _initialize() -> void:
	var w:=World.fresh()
	World.born(w,"a","Synthetic")
	var path:=Paths.path("records-world.json")
	check(World.save_world(w,path),"legacy v23 without records remains valid")
	var original:=FileAccess.get_file_as_string(path)
	var archive:=Archive.empty()
	archive.records=Fixture.seed()
	archive.records.revision=1
	Archive.set_flag(archive,"a",w.people.a.life,"synthetic.accepted")
	var before:=w.duplicate(true)
	check(not Archive.commit(w,archive,path,func(_a,_b):return false) and w==before and FileAccess.get_file_as_string(path)==original,"failed writer changes neither world nor existing disk")
	DirAccess.make_dir_absolute(path+".tmp")
	check(not Archive.commit(w,archive,path,World.save_world) and w==before and FileAccess.get_file_as_string(path)==original,"real staging failure leaves complete previous state")
	DirAccess.remove_absolute(path+".tmp")
	check(Archive.commit(w,archive,path,World.save_world),"single world checkpoint commits optional aggregate")
	var loaded:=World.load_world(path,false)
	check(loaded.version==23 and loaded.record_archive==JSON.parse_string(JSON.stringify(archive)),"legacy world and full aggregate restored together")
	check(not Archive.commit(w,archive,path,World.save_world),"stale concurrent revision cannot overwrite")
	var snapshot:=w.duplicate(true)
	Archive.redact(snapshot,"b","other_life")
	check(not snapshot.has("record_archive") and snapshot.record_archive_view.flags.is_empty() and snapshot.record_archive_view.records.artifacts.is_empty(),"network redaction removes archive and private progress")
	check(Archive.project(w,"a","new_life").flags.is_empty(),"new life does not inherit old flags")
	var bad:=w.duplicate(true)
	bad.record_archive.schema=2
	check(not World.Store.valid(bad),"unknown archive schema rejected before repair")
	bad=w.duplicate(true)
	bad.record_archive.flags.a[w.people.a.life]["private_text"]="CANARY"
	check(not World.Store.valid(bad),"freeform recollection cannot enter flags")
	# Compare against the complete backup, which normal load/checkpoint may advance.
	var backup:=World.Store.read(path+".bak")
	var file:=FileAccess.open(path,FileAccess.WRITE)
	file.store_string("{broken}");file.close()
	loaded=World.load_world(path,false)
	check(not loaded.is_empty() and loaded.get("record_archive",{})==backup.get("record_archive",{}),"existing backup recovers whole earlier state without half archive")
	quit(0 if failures==0 else 1)
