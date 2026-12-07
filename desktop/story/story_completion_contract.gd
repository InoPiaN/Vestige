extends RefCounted
## Local eligibility proposal only. Not a network credential or transfer API.
## A future hub must verify server-trusted completion, never this client dictionary.
const Contract = preload("res://story/main_story_contract.gd")
const Adapter = preload("res://story/story_progress_content.gd")
static func hub_eligibility(adapter: Adapter, runtime: Node, world: Dictionary, actor: String, life: String) -> Dictionary:
	var denied := {"eligible":false,"reason":"story_incomplete","carryover":{}}
	if adapter._authority != "single" or not adapter.available():
		denied.reason = "authority_or_inactive"
		return denied
	if adapter._definition.test_only:
		denied.reason = "synthetic_content"
		return denied
	var state := adapter.progress(runtime,world,actor,life)
	var p := Contract.project(adapter._definition,state)
	if p.is_empty() or not p.complete: return denied
	return {"eligible":true,"reason":"local_story_completed","story_id":adapter.module_id(),"definition_version":adapter._definition.version,"carryover":{}}
static func carryover_candidates() -> Dictionary:
	# No actual record/title/reaction ID has been approved for transfer in P6.
	return {"status":"proposal","records":[],"titles":[],"npc_reactions":[]}
