extends RefCounted
static func seed() -> Dictionary:
	return {"schema":1,"revision":0,"artifacts":{
		"synthetic.original":{"definition":"synthetic.record","form":"original","original":"","discovered_at":"room_a","location":"room_a","author":null,"issuer":null,"owner":null,"custodian":"keeper_a","visibility":"private"},
		"synthetic.copy":{"definition":"synthetic.record","form":"copy","original":"synthetic.original","discovered_at":"room_a","location":"room_a","author":null,"issuer":null,"owner":null,"custodian":"keeper_a","visibility":"private"}},
		"permissions":{
			"move":{"artifact":"synthetic.original","actor":"a","life":"life_a","issuer":"office","from":"room_a","to":"room_b","custodian":"keeper_b","action":"transfer","status":"valid"},
			"read":{"artifact":"synthetic.original","actor":"a","life":"life_a","issuer":"office","from":"room_b","to":"room_b","custodian":"keeper_b","action":"witness_read","status":"valid"}},
		"progress":{},"history":[]}
static func world() -> Dictionary:
	return {"people":{"a":{"life":"life_a","alive":true,"offline":false,"x":2.0,"y":2.0,"room":"village"},"b":{"life":"life_b","alive":true,"offline":false,"x":2.0,"y":2.0,"room":"village"}}}
static func session(permission: String="move") -> Dictionary:
	return {"actor":"a","life":"life_a","permission":permission,"expires":Time.get_ticks_msec()+60000,"location":"room_a" if permission=="move" else "room_b","region":"village","x":2.0,"y":2.0,"radius":1.125,"witness":"keeper_b"}
