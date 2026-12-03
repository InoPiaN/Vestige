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
	matches.sort_custom(func(a,b):
		var a_active: bool = adapters.has(a.owner) and adapters[a.owner].available()
		var b_active: bool = adapters.has(b.owner) and adapters[b.owner].available()
		if a_active != b_active: return a_active
		return a.priority>b.priority if a.priority!=b.priority else a.id<b.id)
	if matches.is_empty(): return {}
	var target: Dictionary = matches[0]
	var adapter: Variant = adapters.get(target.owner)
	# Disabled targets are hints only when no active target or ordinary interaction is available.
	return {"target_id":target.id,"can_collect":adapter != null and adapter.available() and adapter.preview(world,actor,target.id),"priority":target.priority,"disabled":adapter == null or not adapter.available()}
static func failure(status: String, message: String) -> Dictionary:
	return {"recorded":false,"status":status,"message":message}
static func execute(targets: Dictionary, adapters: Dictionary, world: Dictionary, actor: String, life: String, id: String) -> Dictionary:
	if not targets.has(id): return failure("unregistered","지금은 이 대상을 조사할 수 없습니다.")
	var target: Dictionary = targets[id]
	var person: Dictionary = world.get("people",{}).get(actor,{})
	var adapter: Variant = adapters.get(target.owner)
	if adapter == null: return failure("unregistered","지금은 이 대상을 조사할 수 없습니다.")
	var status: String = adapter.access_status(world,actor,life)
	if status != "ok": return adapter.interact(world,actor,life,id)
	if not person.get("alive",false) or person.get("offline",true): return failure("unavailable","살아 있는 인물을 직접 조종할 때 조사할 수 있습니다.")
	if person.get("room","village") != target.region: return failure("region","해당 지역에서 조사해 주세요.")
	if not _in_range(target,person): return failure("distance","조사 대상 가까이에서 E를 누르세요.")
	return adapter.interact(world,actor,life,id)
