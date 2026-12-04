extends RefCounted
## Optional v23 extension, persisted inside the same world file, never a sidecar.
const Records=preload("res://features/records/record_rules.gd")
static func empty() -> Dictionary:
	return {"schema":1,"records":{"schema":1,"revision":0,"artifacts":{},"permissions":{},"progress":{},"history":[]},"flags":{}}
static func valid(archive: Variant) -> bool:
	if not Records.exact(archive,["schema","records","flags"]) or archive.schema!=1: return false
	if not archive.records is Dictionary or not Records.valid(archive.records) or not archive.flags is Dictionary: return false
	for actor in archive.flags:
		if not Records.text(actor) or not archive.flags[actor] is Dictionary: return false
		for life in archive.flags[actor]:
			if not Records.text(life) or not archive.flags[actor][life] is Dictionary: return false
			for flag in archive.flags[actor][life]:
				if not Records.text(flag) or not archive.flags[actor][life][flag] is bool: return false
	return true
static func valid_world(world: Dictionary) -> bool:
	return not world.has("record_archive") or valid(world.record_archive)
static func flags(archive: Dictionary,actor: String,life: String) -> Dictionary:
	return archive.flags.get(actor,{}).get(life,{}).duplicate(true)
static func set_flag(archive: Dictionary,actor: String,life: String,key: String) -> void:
	if not archive.flags.has(actor): archive.flags[actor]={}
	if not archive.flags[actor].has(life): archive.flags[actor][life]={}
	archive.flags[actor][life][key]=true
static func commit(world: Dictionary, candidate: Dictionary, path: String, writer: Callable) -> bool:
	# All authority commands run on the main thread. No await between CAS and save.
	if not valid_world(world) or not valid(candidate): return false
	var old: Dictionary=world.get("record_archive",empty())
	if candidate.records.revision!=old.records.revision+1: return false
	var copy:=world.duplicate(true)
	copy.record_archive=candidate.duplicate(true)
	if not writer.call(copy,path): return false
	# Preserve references held by existing game loops; apply only this aggregate + save timestamp.
	world.record_archive=copy.record_archive
	world.saved=copy.saved
	return true
static func project(world: Dictionary,actor: String,life: String) -> Dictionary:
	var archive: Dictionary=world.get("record_archive",empty())
	if not valid(archive): return {}
	return {"revision":archive.records.revision,"flags":flags(archive,actor,life),"records":Records.projection(archive.records,actor,life)}
static func redact(snapshot: Dictionary,actor: String,life: String) -> void:
	snapshot.record_archive_view=project(snapshot,actor,life)
	snapshot.erase("record_archive")
