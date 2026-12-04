extends RefCounted
## Private aggregate: artifacts, permissions and life-scoped progress commit together.
const Runtime = preload("res://core/module_runtime.gd")
static func exact(value: Variant, keys: Array) -> bool:
	if not value is Dictionary or value.size()!=keys.size(): return false
	for key in keys:
		if not value.has(key): return false
	return true
static func text(value: Variant) -> bool: return value is String and not value.is_empty()
static func integer(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and value>=0 and float(value)==floor(float(value))
static func valid(s: Dictionary) -> bool:
	if not Runtime.json_value(s) or not exact(s,["schema","revision","artifacts","permissions","progress","history"]): return false
	if s.schema!=1 or not integer(s.revision): return false
	for key in ["artifacts","permissions","progress"]:
		if not s[key] is Dictionary: return false
	if not s.history is Array: return false
	for id in s.artifacts:
		var a: Variant=s.artifacts[id]
		if not text(id) or not exact(a,["definition","form","original","discovered_at","location","author","issuer","owner","custodian","visibility"]): return false
		for key in ["definition","discovered_at","location","custodian"]:
			if not text(a[key]): return false
		for key in ["author","issuer","owner"]:
			if a[key]!=null and not text(a[key]): return false
		if a.visibility not in ["private","public"] or a.form not in ["original","copy"]: return false
		if a.form=="original" and a.original!="": return false
		if a.form=="copy":
			if not text(a.original) or not s.artifacts.has(a.original) or a.original==id: return false
			var original: Variant=s.artifacts[a.original]
			if not original is Dictionary or original.get("form")!="original" or original.get("definition")!=a.definition: return false
	for id in s.permissions:
		var p: Variant=s.permissions[id]
		if not text(id) or not exact(p,["artifact","actor","life","issuer","from","to","custodian","action","status"]): return false
		for key in ["artifact","actor","life","issuer","from","to","custodian"]:
			if not text(p[key]): return false
		if not s.artifacts.has(p.artifact) or p.action not in ["transfer","witness_read"] or p.status not in ["valid","used","revoked"]: return false
	for actor in s.progress:
		if not text(actor) or not s.progress[actor] is Dictionary: return false
		for life in s.progress[actor]:
			var p: Variant=s.progress[actor][life]
			if not text(life) or not exact(p,["transferred","observed"]): return false
			for key in ["transferred","observed"]:
				if not p[key] is Array: return false
				var seen := {}
				for id in p[key]:
					if not text(id) or not s.artifacts.has(id) or seen.has(id): return false
					seen[id]=true
	for h in s.history:
		if not exact(h,["actor","life","artifact","permission","action","from","to","revision"]): return false
		for key in ["actor","life","artifact","permission","from","to"]:
			if not text(h[key]): return false
		if not s.artifacts.has(h.artifact) or not s.permissions.has(h.permission) or h.action not in ["transfer","witness_read"] or not integer(h.revision) or h.revision>s.revision: return false
	return true

static func apply(s: Dictionary, request: Dictionary) -> Dictionary:
	if not valid(s) or not exact(request,["actor","life","permission","revision"]): return {}
	if not text(request.actor) or not text(request.life) or not text(request.permission) or not integer(request.revision): return {}
	if request.revision!=s.revision or not s.permissions.has(request.permission): return {}
	var permit: Dictionary=s.permissions[request.permission]
	if permit.actor!=request.actor or permit.life!=request.life or permit.status!="valid": return {}
	var artifact: Dictionary=s.artifacts[permit.artifact]
	if artifact.location!=permit.from: return {}
	var next := s.duplicate(true)
	if not next.progress.has(request.actor): next.progress[request.actor]={}
	if not next.progress[request.actor].has(request.life): next.progress[request.actor][request.life]={"transferred":[],"observed":[]}
	var progress: Dictionary=next.progress[request.actor][request.life]
	var field: String="transferred" if permit.action=="transfer" else "observed"
	if permit.artifact in progress[field]: return {}
	if permit.action=="transfer":
		next.artifacts[permit.artifact].location=permit.to
		next.artifacts[permit.artifact].custodian=permit.custodian
	elif permit.to!=permit.from: return {}
	next.permissions[request.permission].status="used"
	progress[field].append(permit.artifact)
	next.revision+=1
	next.history.append({"actor":request.actor,"life":request.life,"artifact":permit.artifact,"permission":request.permission,"action":permit.action,"from":permit.from,"to":permit.to,"revision":next.revision})
	return next if valid(next) else {}

static func projection(s: Dictionary, actor: String, life: String) -> Dictionary:
	# No permissions/history/private author fields or other lives leave this boundary.
	if not valid(s): return {}
	var result := {"artifacts":{},"progress":s.progress.get(actor,{}).get(life,{}).duplicate(true)}
	for id in s.artifacts:
		var a: Dictionary=s.artifacts[id]
		if a.visibility=="public": result.artifacts[id]={"form":a.form,"location":a.location}
	return result
