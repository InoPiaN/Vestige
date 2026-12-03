extends "res://content/interaction_content.gd"
func combine(world: Dictionary, actor: String, life: String, first: String, second: String) -> Dictionary:
	var status := access_status(world,actor,life)
	if status != "ok": return {"accepted":false,"status":status,"text":"현재 이 기록을 검토할 수 없습니다."}
	return _combine(world,actor,first,second)
func _combine(_world: Dictionary, _actor: String, _first: String, _second: String) -> Dictionary:
	return {"accepted":false,"text":"지원하지 않는 검토 요청입니다."}
