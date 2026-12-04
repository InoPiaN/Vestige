extends RefCounted
## Provisional presentation and placement, not canonical dialogue or evidence IDs.
const STATUS="provisional"
const ID="provisional.storm_records"
const ARTIFACT="provisional.storm_records.rubbing_original"
const HOUSE="provisional.storm_records.house"
const VAULT="provisional.storm_records.custody"
const AUTHORITY="provisional.authority.records"
const CUSTODIAN="provisional.role.custodian"
const NPC=preload("res://story/chapter1_dialogue.gd")
const LABELS={"sera":"세라 · 자료 보존 의뢰","bran":"브란 · 폭풍 사건 회상","house":"관리 중인 빈집 · 임시 위치"}
const ACTIONS={"accept":"정식 자료 목록 조사 의뢰 수락","enter":"출입 허가 확인 후 조사 시작","list":"자료 목록 작성","discover":"낡은 탁본 확인","recall":"발견한 기록을 바탕으로 회상 확인","share":"회상 공유 선택","keep_private":"회상 공유하지 않기","report":"자료 목록 보고","permit":"공식 서면 반출 허가 확인","transfer":"허가에 따라 원본을 보관 공간으로 이관","confirm_custody":"이미 이관된 원본의 보관 확인","review":"세라 입회 아래 원본 재열람 요청","observe":"가장자리의 물리적 특징 관찰"}
const SUMMARY="진행 안내용 요약 · 정본 대사 원문 아님\n이렌과 브란은 신념 차이로 갈등했던 가까운 친구다. 폭풍 뒤 무너진 집과 훼손된 묘비 문제는 해결됐지만 감정의 상처는 남았다. 서로의 두려움을 충분히 듣지 못했다.\n이 사건과 이렌의 실종 사이 인과는 확인되지 않았다."
const OBSERVATION="관찰: 탁본 가장자리에 오래되어 보이는 마모·찢김 유형의 손상이 있다. 정확한 원인·시점·행위자는 확인되지 않았다."
static func point(station: String) -> Dictionary:
	if station=="house": return {"x":17.0,"y":4.0,"region":"village","radius":1.125}
	if station in ["sera","bran"]:
		var n: Dictionary=NPC.NPCS[station]
		return {"x":n.x,"y":n.y,"region":"village","radius":NPC.RADIUS}
	return {}
