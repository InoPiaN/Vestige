extends "res://core/game_module.gd"
## Trusted adapter contract. Domain state remains in the existing world owner.
var _bound := false
var _active := false
var _authority := ""
func adapter_key() -> String: return ""
func bind_authority(role: String) -> bool:
	if _bound or role not in ["single", "server", "client"]: return false
	_authority = role
	_bound = true
	return true
func on_enable() -> bool:
	if not _bound: return false
	_active = true
	return true
func on_disable() -> void: _active = false
func available() -> bool: return _bound and _active
func _allowed(world: Dictionary, actor: String, life: String) -> bool:
	return available() and _authority in ["single", "server"] and not life.is_empty() and world.get("people", {}).get(actor, {}).get("life", "") == life
func interact(world: Dictionary, actor: String, life: String, target: String) -> Dictionary:
	if not _allowed(world, actor, life):
		return {"recorded":false, "message":"콘텐츠 상태 또는 생애·권한을 확인할 수 없습니다."}
	return _interact(world, actor, life, target)
func read_state(world: Dictionary, actor: String, life: String) -> Dictionary:
	if not _allowed(world, actor, life): return {}
	return _read_state(world.people[actor]).duplicate(true)
func preview(_world: Dictionary, _actor: String, _target: String) -> bool: return true
func _interact(_world: Dictionary, _actor: String, _life: String, _target: String) -> Dictionary:
	return {"recorded":false, "message":"지원하지 않는 콘텐츠 요청입니다."}
func _read_state(_person: Dictionary) -> Dictionary: return {}
