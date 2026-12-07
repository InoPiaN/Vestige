extends RefCounted
## Policy boundary, not an entitlement issuer. No client-provided completion evidence.
const Game = preload("res://story/story_game_integration.gd")
const Completion = preload("res://story/story_completion_contract.gd")
static func policy(product_requested: bool, editor_environment: bool) -> String:
	return "development" if editor_environment and not product_requested else "product"
static func local_complete(world: Dictionary, entries: Array, actor: String, life: String) -> bool:
	if not world.get("people",{}).get(actor,{}).get("alive",false): return false
	var bound := Game.open(world,entries,"single")
	if not bound.accepted: return false
	var complete := false
	for entry in entries:
		if not entry.get("grants_multiplayer_entry",false): continue
		if Completion.hub_eligibility(bound.adapters[entry.definition.id],bound.runtime,world,actor,life).eligible: complete = true
	Game.close(bound)
	return complete
static func server_allows(mode: String, actor: String, trusted_verifier: Callable) -> bool:
	if actor.is_empty(): return false
	if mode == "development": return true
	if mode != "product" or not trusted_verifier.is_valid(): return false
	# Callable supplied by server composition, never a field from register_player RPC.
	var verified: Variant = trusted_verifier.call(actor)
	return verified is bool and verified
