extends "res://content/interaction_content.gd"
const Data=preload("res://story/record_episode_data.gd")
const Archive=preload("res://features/records/record_archive.gd")
const Records=preload("res://features/records/record_rules.gd")
var generation := 0
func on_enable() -> bool:
	generation += 1
	return super.on_enable()
func on_disable() -> void:
	generation += 1
	super.on_disable()
func module_id() -> String: return Data.ID
func adapter_key() -> String: return "provisional.storm_records_adapter"
static func definition() -> Dictionary:
	return {"content_id":Data.ID,"content_version":1,"state_schema_version":1,"test_only":false,"approval_status":"approved","dependencies":[],"definitions":[],"references":[],"canon_sources":[{"path":"docs/story/CHAPTER_I_APPROVED_DECISIONS.md","decision_id":"DEC-01..DEC-02AC; provisional implementation authorized","revision":"ad3eea6"}],"state_scope":{"owner":"world","lifetime":"world","visibility":"private"},"adapter":"provisional.storm_records_adapter","migration":{"policy":"reject_preserve"}}
static func nearby(world: Dictionary,actor: String) -> String:
	var p: Dictionary=world.get("people",{}).get(actor,{})
	if p.is_empty() or not p.get("alive",false) or p.get("offline",true): return ""
	for station in ["sera","bran","house"]:
		var at:=Data.point(station)
		if p.get("room","village")==at.region and Vector2(p.x,p.y).distance_to(Vector2(at.x,at.y))<at.radius: return station
	return ""
static func options(view: Dictionary,station: String,witness: bool=false) -> Array:
	var f: Dictionary=view.get("flags",{})
	var result: Array=[]
	if station=="sera":
		if not f.get("accepted",false): result.append("accept")
		if f.get("recalled",false) and not f.get("sharing_decided",false): result.append_array(["share","keep_private"])
		if f.get("listed",false) and f.get("discovered",false) and not f.get("reported",false): result.append("report")
		if f.get("reported",false) and not f.get("permitted",false): result.append("permit")
		if f.get("permitted",false) and not f.get("transferred",false): result.append("confirm_custody")
		if f.get("transferred",false) and not f.get("observed",false): result.append("observe" if witness else "review")
	elif station=="bran":
		if f.get("discovered",false) and not f.get("recalled",false): result.append("recall")
	elif station=="house":
		if f.get("accepted",false) and not f.get("entered",false): result.append("enter")
		if f.get("entered",false) and not f.get("listed",false): result.append("list")
		if f.get("listed",false) and not f.get("discovered",false): result.append("discover")
		if f.get("permitted",false) and not f.get("transferred",false): result.append("transfer")
	return result
static func guidance(view: Dictionary) -> String:
	var f: Dictionary=view.get("flags",{})
	if not f.get("accepted",false): return "세라에게 정식 자료 목록 조사 의뢰를 받으세요."
	if not f.get("discovered",false): return "관리 중인 빈집(임시 위치 17,4)에서 출입 허가를 확인하고 남겨진 자료 목록을 작성하세요."
	if not f.get("reported",false): return "세라에게 목록을 보고하세요. 브란의 회상 확인과 공유는 선택이며 보고 완료와 독립적입니다."
	if not f.get("permitted",false): return "세라 보관 공간에서 공식 서면 반출 허가 사본을 확인하세요."
	if not f.get("transferred",false): return "빈집에서 원본을 이관하거나, 이미 이관된 경우 세라에게 보관을 확인하세요."
	if not f.get("observed",false): return "세라에게 입회 재열람을 요청하세요."
	return "자료 보존 절차 완료. 물리적 특징을 확인했으며 손상 원인은 미확정입니다."
static func artifact(definition_id: String, location: String, custodian: String, form: String="original", original: String="") -> Dictionary:
	return {"definition":definition_id,"form":form,"original":original,"discovered_at":location,"location":location,"author":null,"issuer":null,"owner":null,"custodian":custodian,"visibility":"private"}
func prepare(world: Dictionary,actor: String,life: String,action: String,revision: int,station: String,witness: bool=false) -> Dictionary:
	if not _allowed(world,actor,life) or nearby(world,actor)!=station or station.is_empty(): return {}
	if not Archive.valid_world(world): return {}
	var view:=Archive.project(world,actor,life)
	if revision!=view.revision or not action in options(view,station,witness): return {}
	var next: Dictionary=world.get("record_archive",Archive.empty()).duplicate(true)
	var records: Dictionary=next.records
	var scope: String=(actor+":"+life).sha256_text()
	var move_id: String="provisional.move."+scope
	var read_id: String="provisional.read."+scope
	var flag: String={"accept":"accepted","enter":"entered","list":"listed","discover":"discovered","recall":"recalled","report":"reported","permit":"permitted","transfer":"transferred","confirm_custody":"transferred","observe":"observed"}.get(action,"")
	if action=="review":
		if not records.artifacts.has(Data.ARTIFACT) or records.artifacts[Data.ARTIFACT].location!=Data.VAULT: return {}
		return {"review":true}
	if action=="discover" and not records.artifacts.has(Data.ARTIFACT):
		records.artifacts[Data.ARTIFACT]=artifact("provisional.rubbing",Data.HOUSE,"provisional.role.house_keeper")
	if action in ["share","keep_private"]:
		Archive.set_flag(next,actor,life,"sharing_decided")
		if action=="share": Archive.set_flag(next,actor,life,"shared")
	if action=="permit":
		if not records.artifacts.has(Data.ARTIFACT): return {}
		var original_id: String="provisional.permit_original."+scope
		var copy_id: String="provisional.permit_copy."+scope
		records.artifacts[original_id]=artifact("provisional.permission_document",Data.AUTHORITY,Data.AUTHORITY)
		records.artifacts[original_id].issuer=Data.AUTHORITY
		records.artifacts[copy_id]=artifact("provisional.permission_document",Data.VAULT,Data.CUSTODIAN,"copy",original_id)
		records.artifacts[copy_id].issuer=Data.AUTHORITY
		for permission in [move_id,read_id]:
			records.permissions[permission]={"artifact":Data.ARTIFACT,"actor":actor,"life":life,"issuer":Data.AUTHORITY,"from":Data.HOUSE if permission==move_id else Data.VAULT,"to":Data.VAULT,"custodian":Data.CUSTODIAN,"action":"transfer" if permission==move_id else "witness_read","status":"valid"}
	if action in ["transfer","observe"]:
		var updated:=Records.apply(records,{"actor":actor,"life":life,"permission":move_id if action=="transfer" else read_id,"revision":revision})
		if updated.is_empty(): return {}
		next.records=updated
	elif action=="confirm_custody":
		if not records.artifacts.has(Data.ARTIFACT) or records.artifacts[Data.ARTIFACT].location!=Data.VAULT: return {}
	if not flag.is_empty(): Archive.set_flag(next,actor,life,flag)
	next.records.revision=revision+1
	return next if Archive.valid(next) else {}
