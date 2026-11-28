extends RefCounted
## Composition-layer migration experiment. Not used by the production save path.
const WorldStore = preload("res://world_store.gd")
const Runtime = preload("res://core/module_runtime.gd")
const ModuleStore = preload("res://core/module_store.gd")
const FORMAT := "vestige.world_modules"

static func valid(bundle: Dictionary, runtime: Runtime) -> bool:
	if not Runtime.json_value(bundle): return false
	if bundle.size() != 4 or bundle.get("format") != FORMAT or bundle.get("envelope_version") != 1: return false
	if not bundle.get("world") is Dictionary or not bundle.get("modules") is Dictionary: return false
	if bundle.world.get("version") != 23 or not WorldStore.valid(bundle.world): return false
	return runtime.accepts_snapshot(bundle.modules)

static func _world_json_compatible(value: Variant, depth: int = 0) -> bool:
	if depth > 64: return false
	if value is Dictionary:
		for key in value:
			if not (key is String or key is StringName) or not _world_json_compatible(value[key],depth+1): return false
		return true
	if value is Array:
		for entry in value:
			if not _world_json_compatible(entry,depth+1): return false
		return true
	return Runtime.json_value(value)

static func pack(world: Dictionary, runtime: Runtime) -> Dictionary:
	if not runtime.can_checkpoint() or not _world_json_compatible(world): return {}
	# Legacy world dictionaries use StringName keys. Normalize only here, after
	# rejecting non-JSON values; keep the Core module contract strictly JSON.
	var stored_world: Dictionary = JSON.parse_string(JSON.stringify(world,"",true,true))
	var bundle := {"format":FORMAT,"envelope_version":1,"world":stored_world,"modules":runtime.snapshot()}
	return bundle if valid(bundle,runtime) else {}

static func export_v23_copy(source: String, destination_directory: String, runtime: Runtime) -> bool:
	# The source is read-only. A new directory prevents overwriting an existing save.
	if not FileAccess.file_exists(source): return false
	var bundle := pack(WorldStore.read(source),runtime)
	if bundle.is_empty(): return false
	if DirAccess.make_dir_absolute(destination_directory) != OK: return false
	var target := destination_directory.path_join("bundle.json")
	var file := FileAccess.open(target + ".tmp",FileAccess.WRITE)
	if file == null: return false
	if not file.store_string(JSON.stringify(bundle,"",true,true)): return false
	file.flush()
	if file.get_error() != OK: return false
	file.close()
	if not valid(ModuleStore.read(target + ".tmp"),runtime): return false
	return DirAccess.rename_absolute(target + ".tmp",target) == OK

static func restore_world(bundle: Dictionary, runtime: Runtime) -> Dictionary:
	# No caller world is touched. Commit the returned world only on success.
	if not valid(bundle,runtime): return {}
	if not runtime.restore(bundle.modules): return {}
	return bundle.world.duplicate(true)
