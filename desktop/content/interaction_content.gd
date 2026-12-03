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
func access_status(world: Dictionary, actor: String, life: String) -> String:
	if not _bound: return "unregistered"
	if _authority not in ["single","server"]: return "authority"
	if life.is_empty() or world.get("people",{}).get(actor,{}).get("life","") != life: return "life_mismatch"
	if not _active: return "inactive"
	return "ok"
func interact(world: Dictionary, actor: String, life: String, target: String) -> Dictionary:
	var status := access_status(world,actor,life)
	if status != "ok":
		var message: String = {"inactive":"지금은 이 조사를 진행할 수 없습니다.","life_mismatch":"생애가 변경되어 요청을 취소했습니다."}.get(status,"현재 이 요청을 진행할 수 없습니다.")
		return {"recorded":false,"status":status,"message":message}
	return _interact(world, actor, life, target)
func read_state(world: Dictionary, actor: String, life: String) -> Dictionary:
	if not _allowed(world, actor, life): return {}
	return _read_state(world.people[actor]).duplicate(true)
func preview(_world: Dictionary, _actor: String, _target: String) -> bool: return true
func _interact(_world: Dictionary, _actor: String, _life: String, _target: String) -> Dictionary:
	return {"recorded":false, "message":"지원하지 않는 콘텐츠 요청입니다."}
func _read_state(_person: Dictionary) -> Dictionary: return {}
