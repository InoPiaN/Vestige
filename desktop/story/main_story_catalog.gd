extends RefCounted
## Development skeleton only. Labels/order are not approved scene content.
## Not included in Chapter I/P5 or production composition.
static func definition() -> Dictionary:
	var d := {"id":"main.progress","version":1,"test_only":false,"chapters":[],"scenes":[]}
	for part in ["prologue","act_i","act_ii","act_iii","act_iv","act_v","epilogue"]:
		var chapter: String = "main.progress." + part
		var scene: String = chapter + ".unapproved"
		d.chapters.append({"id":chapter,"status":"blocked","required":[scene]})
		d.scenes.append({"id":scene,"chapter":chapter,"status":"placeholder","requires":[],"choices":[],"when":{}})
	return d
