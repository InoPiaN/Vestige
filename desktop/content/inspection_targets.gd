extends RefCounted
## Stateless validation/selection over explicitly assembled targets. No registry or event bus.
const Adapter = preload("res://content/interaction_content.gd")
static func validate(registry, definitions: Array, adapters: Dictionary) -> Dictionary:
	var targets := {}
	for raw in definitions:
		if not raw is Dictionary: return {"accepted":false,"code":"target_schema"}
		for key in ["id","owner","region","adapter","source"]:
			if not raw.get(key) is String or raw[key].is_empty(): return {"accepted":false,"code":"target_schema"}
		if targets.has(raw.id): return {"accepted":false,"code":"duplicate_target"}
		var owner: Dictionary = registry.definition(raw.owner)
		var adapter: Variant = adapters.get(raw.owner)
		if owner.is_empty() or not adapter is Adapter or adapter.module_id()!=raw.owner or adapter.adapter_key()!=raw.adapter or owner.adapter!=raw.adapter:
			return {"accepted":false,"code":"target_binding"}
		if raw.get("precondition") != "adapter" or not raw.get("priority") is int:
			return {"accepted":false,"code":"target_policy"}
		for key in ["x","y","radius"]:
			if not (raw.get(key) is float or raw.get(key) is int) or not is_finite(float(raw[key])):
				return {"accepted":false,"code":"target_position"}
		if raw.radius<=0: return {"accepted":false,"code":"target_position"}
		targets[raw.id] = raw.duplicate(true)
	return {"accepted":true,"code":"targets_valid","targets":targets}
static func _in_range(target: Dictionary, person: Dictionary) -> bool:
	return not person.is_empty() and person.get("alive",false) and not person.get("offline",true) and person.get("room","village")==target.region and Vector2(person.x,person.y).distance_to(Vector2(target.x,target.y)) < target.radius
static func candidate(targets: Dictionary, adapters: Dictionary, world: Dictionary, actor: String) -> Dictionary:
	var person: Dictionary = world.get("people",{}).get(actor,{})
	var matches: Array = []
	for target in targets.values():
		if _in_range(target,person): matches.append(target)
	matches.sort_custom(func(a,b): return a.priority>b.priority if a.priority!=b.priority else a.id<b.id)
	if matches.is_empty(): return {}
	var target: Dictionary = matches[0]
	var adapter: Variant = adapters.get(target.owner)
	# Disabled/blocked targets still consume E: never fall through to another action.
	return {"target_id":target.id,"can_collect":adapter != null and adapter.available() and adapter.preview(world,actor,target.id),"priority":target.priority}
static func execute(targets: Dictionary, adapters: Dictionary, world: Dictionary, actor: String, life: String, id: String) -> Dictionary:
	if not targets.has(id): return {"recorded":false,"message":"등록되지 않은 조사 대상입니다."}
	var target: Dictionary = targets[id]
	if not _in_range(target,world.get("people",{}).get(actor,{})):
		return {"recorded":false,"message":"현재 지역과 조사 대상까지의 거리를 확인하세요."}
	var adapter: Variant = adapters.get(target.owner)
	if adapter == null: return {"recorded":false,"message":"조사 어댑터가 없습니다."}
	# Adapter validates authority/life and authoritative domain prerequisites at execution time.
	return adapter.interact(world,actor,life,id)
