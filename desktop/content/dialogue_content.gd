extends "res://content/interaction_content.gd"
## Caller owns session issuance/storage. This boundary rechecks trusted session context.
func open(world: Dictionary, actor: String, life: String, npc: String) -> Dictionary:
	if not _allowed(world,actor,life): return {}
	return _talk(world,actor,npc,"","")
func choose(world: Dictionary, actor: String, life: String, session: Dictionary, token: String, choice: String, now: int) -> Dictionary:
	if not _allowed(world,actor,life): return {}
	if token.is_empty() or session.get("token","")!=token or session.get("actor_id","")!=actor or session.get("life_id","")!=life:
		return {}
	if now>int(session.get("expires_at",0)) or not choice in session.get("choices",[]): return {}
	return _talk(world,actor,String(session.get("npc_id","")),choice,String(session.get("npc_id","")))
func _talk(_world: Dictionary, _actor: String, _npc: String, _choice: String, _active: String) -> Dictionary: return {}
