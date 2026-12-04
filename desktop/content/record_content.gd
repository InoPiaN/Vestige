extends "res://content/interaction_content.gd"
## Trusted aggregate adapter. Not registered by production assembly yet.
const Records = preload("res://features/records/record_rules.gd")
var _seed: Dictionary
func _init(seed: Dictionary) -> void: _seed=seed.duplicate(true)
func module_id() -> String: return "records.archive"
func adapter_key() -> String: return "records.archive_adapter"
func initial_state() -> Dictionary: return _seed.duplicate(true)
func valid_state(state: Dictionary) -> bool: return Records.valid(state)
func reduce(state: Dictionary,event: Dictionary) -> Dictionary:
	if event.type!="records.apply": return {"accepted":false}
	var next := Records.apply(state,event.payload)
	return {"accepted":not next.is_empty(),"state":next}
# actor comes from authenticated peer mapping, not a client-supplied identity.
# trusted_session must be issued/revalidated by the owning interaction service.
func request(runtime, world: Dictionary, actor: String, life: String, command: Dictionary, trusted_session: Dictionary) -> bool:
	if not _allowed(world,actor,life): return false
	var person: Dictionary=world.people[actor]
	if not person.get("alive",false) or person.get("offline",true): return false
	if not Records.exact(command,["id","permission","revision"]) or not Records.text(command.id): return false
	if not Records.text(command.permission): return false
	var state: Dictionary=runtime.state_for(module_id())
	var permit: Dictionary=state.get("permissions",{}).get(command.permission,{})
	if permit.is_empty(): return false
	# The session is transient. Absolute current tick comes from the authority clock.
	if trusted_session.get("actor")!=actor or trusted_session.get("life")!=life or trusted_session.get("permission")!=command.permission: return false
	if not Records.integer(trusted_session.get("expires")) or Time.get_ticks_msec()>=trusted_session.expires: return false
	if trusted_session.get("location")!=permit.from or person.get("room","village")!=trusted_session.get("region"): return false
	for key in ["x","y","radius"]:
		var value: Variant=trusted_session.get(key)
		if not (value is int or value is float) or not is_finite(float(value)): return false
	if trusted_session.radius<=0 or Vector2(person.x,person.y).distance_to(Vector2(trusted_session.x,trusted_session.y))>=trusted_session.radius: return false
	if permit.action=="witness_read" and trusted_session.get("witness")!=permit.custodian: return false
	return runtime.dispatch(module_id(),{"id":command.id,"type":"records.apply","payload":{"actor":actor,"life":life,"permission":command.permission,"revision":command.revision}})
