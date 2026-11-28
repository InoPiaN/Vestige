extends RefCounted
## Experimental standalone envelope store. Not a sidecar for production world saves.
const Runtime = preload("res://core/module_runtime.gd")
static func read(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null: return {}
	var value: Variant = JSON.parse_string(file.get_as_text())
	return value if value is Dictionary else {}

static func save(runtime: Runtime, path: String) -> bool:
	if not runtime.can_checkpoint() or path.is_empty(): return false
	# Never replace an incompatible/corrupt file with a fresh runtime's defaults.
	if FileAccess.file_exists(path) and not runtime.accepts_snapshot(read(path)): return false
	var snapshot := runtime.snapshot()
	if not runtime.accepts_snapshot(snapshot): return false
	var file := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if file == null: return false
	if not file.store_string(JSON.stringify(snapshot)): return false
	file.flush()
	if file.get_error() != OK: return false
	file.close()
	if not runtime.accepts_snapshot(read(path + ".tmp")): return false
	return DirAccess.rename_absolute(path + ".tmp", path) == OK

static func restore(runtime: Runtime, path: String) -> bool:
	if not FileAccess.file_exists(path): return false
	return runtime.restore(read(path))
