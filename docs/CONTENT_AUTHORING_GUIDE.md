# 기존 콘텐츠 연결 가이드
2026-12-08 · P7 기준 검토. 아래 1~3절은 P4의 기존 조사·대화·추론 재사용 예제이며, P7 저장·진행 연결은 상단 보충과 [제작 인계](CONTENT_PRODUCTION_HANDOFF.md)를 따른다. 이 문서는 승인된 기존 콘텐츠를 연결하는 개발 가이드다. 새 사실·증거·결말의 승인을 대신하지 않는다.

## P7 제작 전환 기준
기반 시스템 확장은 보류한다. 정본/콘텐츠 자료가 제공되면 현재 계약으로 작은 콘텐츠 단위를 연결한다. 제작용 메인 장면0, 사람 P5/P6/P7 QA 미실행 상태다. 신규 지역/NPC/음악까지 데이터만 넣으면 작동하는 도구가 완성된 것은 아니다.

- 콘텐츠별 입력/실제 연결 파일/미구현 경계: [콘텐츠 제작 인계 명세](CONTENT_PRODUCTION_HANDOFF.md).
- 장/장면 그래프: [스토리 작성 가이드](STORY_CONTENT_AUTHORING.md). 메인 조립은 `desktop/story/story_game_content.gd`, 제1장 조립은 `desktop/story/chapter1_content_assembly.gd`로 구분.
- 저장: v23 선택적 story_archive, 이벤트/분기/정의 버전 보존, 장/목표/지식은 재계산. 모듈 집합이나 정의 버전 변경에 대한 자동 이관은 없다.
- 권한: 기존 서버 검증 후 고정 route 사용. investigation=target, dialogue=NPC:choice, evidence=정렬된 증거 ID쌍, record=action. 범용 완료 RPC를 추가하지 않는다.
- 테스트:1572 PASS는 P7 최종 실행 결과, 실제 ENet PASS와 사람 QA는 별개. 이번 문서 갱신으로 재실행한 결과가 아니다.

## 공통 작업 순서
1. docs/story-canon-recovery@ad3eea6와 해당 승인 결정/구현 대응표를 확인한다. 미복원 장면을 채우지 않는다.
2. 기존 규칙을 찾는다. 물리 증거는 chapter1_investigation, 대화는 chapter1_dialogue, 추론은 evidence_board_rules/chapter1_rules가 원본이다.
3. manifest와 어댑터를 명시적 chapter1_content_assembly에 등록한다. Core 파일/새 Manager/Event Bus를 만들 필요가 없다.
4. 기존 테스트와 같은 합성 world/임시 파일로 검증한다. 사용자 저장을 QA fixture로 사용하지 않는다.
5. 새 기능 동작과 등록 여부를 구분하고 코드 커밋/검사 결과/수동 QA 미실행 여부를 기록한다.

현재 준비된 계약:
- ContentBinding.build(definitions,adapters,role,test_mode=false)는 Registry 검증→실제 ID/key/schema/dependencies 대조→비활성 Runtime을 만든다.
- main.ensure_inspection_content는 타깃 검증 후 기존 Runtime으로 활성화한다. 직접 여러 번 구독하거나 자동 스캔하지 않는다.
- manifest의 content_version과 state_schema_version은 별개다. approval_status=approved, test_only=false, canon_sources에는 고정 커밋/문서/결정 ID를 넣는다. 승인 문자열이 실질 승인을 보증하지는 않는다.
- state_scope는 person/life/private다. 제1장 실제 증거/관계는 world.people[actor].story에 저장하고 Runtime에 중복 사본을 두지 않는다. P5 기록은 world.record_archive, P7 메인 진행은 world.story_archive의 Runtime snapshot에 별도로 저장한다. 서로 강제로 병합하지 않는다.
- adapter 인자는 신뢰된 조립 코드가 제공한다. actor는 로컬 me 또는 서버 peers[peer], life는 요청 당시 생애다. RPC payload에서 actor/완료/보상/지식 값을 받아 쓰지 않는다.

## 1. 물리적 조사 대상
필요 파일: 기존 규칙 정의 + chapter1_content_assembly.gd의 CONTENT 행 + 테스트. 이미 존재하는 조사에 한해 공통 Chapter1EvidenceContent가 기존 Interaction Adapter를 호출한다.

현재 E06의 최소 예:
```gdscript
{"owner":"chapter1.token", "target":"kael_token", "logical":"E06"}
```
이 한 행으로 definitions/adapters/targets가 생성된다. 현재 E01/E05/E06/E07/E13을 같은 방식으로 등록했다. 새로운 evidence ID나 사실 텍스트를 이 예제에서 만들어내지 않는다.

생성되는 타깃: id,owner,region,x,y,radius,priority,adapter,source,precondition='adapter'. 위치·거리·출처는 기존 EVIDENCE에서 읽는다. priority는 조사 후보 안에서 큰 값 우선, 동률은 id 순이다. 활성 대상이 비활성 대상보다 우선한다. 비활성만 남아도 정상 시설/NPC 상호작용을 가리지 않는다.

호출 예:
```gdscript
var reply = InspectionTargets.execute(targets, adapters, world, actor, request_life, "kael_token")
# reply.recorded / reply.message / reply.status
```
실제 실행은 main.perform("chapter1_inspect",target) 경로를 사용한다. client에서 어댑터를 직접 실행하지 않는다. 서버는 peer의 현재 생애와 요청 생애를 대조한다. 대상 후보의 can_collect는 UI 예측값일 뿐 실행 권한이 아니다. 늑대·중복·거리 등은 실행 시 다시 검사한다.

실패 상태: unregistered/inactive/authority/life_mismatch/unavailable/region/distance/prerequisite/duplicate. 일반 사용자에게 status나 내부 ID를 그대로 출력하지 않고 message를 표시한다. status는 개발·검증용 분류다. 미발견 증거의 source/fact를 거절 응답에 추가하지 않는다.

필수 테스트: 구버전 경로와 상태·메시지 동등성, 늑대 전/후, 다른 지역/거리/생애, 미등록/비활성, 중복/재활성, 타인 격리, N, v23 재실행, 시설과 중첩 우선순위. 예: test_remaining_content.gd, test_content_feedback.gd.

## 2. NPC 대화 기반 증거
필요 파일: content/dialogue_content.gd를 상속한 콘텐츠 어댑터 + manifest/조립 + 기존 대화 규칙 + 테스트. E08은 타깃 목록에 넣지 않는다.

현재 구현의 최소 위임 형태(기존 모듈의 설명이며 중복 등록하지 않는다):
```gdscript
extends "res://content/dialogue_content.gd"
const Bridge = preload("res://story/chapter1_bridge.gd")
const Evidence = preload("res://story/chapter1_evidence_content.gd")
func module_id(): return "chapter1.dialogue"
func adapter_key(): return "chapter1.dialogue_adapter"
static func definition(): return Evidence.make_definition("chapter1.dialogue", "E08")
func _talk(world, actor, npc, choice, active):
    return Bridge.talk(world, actor, npc, choice, active)
```
실제 파일 chapter1_dialogue_content.gd는 추론 모듈 비활성 시 세라 검토 선택지도 필터링한다. module_id/adapter_key/definition은 해당 파일의 승인된 manifest를 따른다.

등록: assembly.definitions에 Dialogue.definition(), adapters에 Dialogue.ID:Dialogue.new(). main은 현재 chapter1.dialogue 역할에 연결되어 있다. 새로운 장의 별도 대화 모듈은 명시적인 조립/역할 라우팅 추가가 필요하다. 임의 NPC를 자동 인식하는 범용 대화 편집기가 완성된 것은 아니다.

실행 순서:
1. open(world,actor,life,npc)로 기존 대화 시작/선택지를 받는다.
2. main.make_dialogue_session이 actor_id,token,npc_id,life_id,expires_at,choices를 만든다. 서버는 peer별, 싱글은 local_dialogue_session에 보관한다.
3. choose(world,actor,life,session,token,choice,now)는 등록·활성·권한·세션을 검증한 뒤 원래 대화 규칙에 위임한다.
4. 서버가 반환한 선택지로 세션을 갱신한다. 재접속/새 생애에 이전 세션을 복원하지 않는다.

E08 생성은 카엘의 kael_token 선택에 한정된다. E06 보유/카엘 거리/현재 세션이 필요하며 기존 record_kael_statement를 재사용한다. 방문 진술은 사실의 증명이나 책임 인정이 아니다. 빈 Dictionary는 대화 거절이며 성공으로 표시하지 않는다. 세션은 저장하지 않고 증거는 기존 v23 story에 저장한다.

필수 테스트: E06 없음, 위조·타인·만료·이전 생애 세션, NPC 거리/지역, 비활성 및 열린 세션 중 비활성, 중복 진술, 저장/재접속. 예: test_dialogue_content.gd, network_chapter1.gd.

## 3. 복수 증거 조합·추론
필요 파일: content/inference_content.gd를 상속한 어댑터 + manifest/조립 + 기존 보드 규칙 + 테스트.

현재 최소 위임 형태:
```gdscript
extends "res://content/inference_content.gd"
const Bridge = preload("res://story/chapter1_bridge.gd")
const Evidence = preload("res://story/chapter1_evidence_content.gd")
func module_id(): return "chapter1.inferences"
func adapter_key(): return "chapter1.inferences_adapter"
static func definition(): return Evidence.make_definition("chapter1.inferences", "I03/I04/I07")
func _combine(world, actor, first, second):
    return Bridge.reconstruct(world, actor, first, second)
```
chapter1.inferences를 등록하고 main.reconstruct_registered를 통해 호출한다. 기존 증거 보드의 I03(E05+E07), I04(E06+E08), I07(E07+E13)만 사용한다. UI와 request_id 중복/순서 검사를 재사용한다. RPC에는 request_life가 필수이며 빈 값/불일치는 domain 호출 전에 거절한다.

세라 대화 어댑터는 optional review_content로 동일 추론 모듈의 활성 여부를 조회한다. 일반 NPC 대화는 추론 모듈 없이도 가능하므로 필수 lifecycle dependency로 묶지 않는다. 추론 비활성 시 새 verify 선택지를 숨기고 이미 열린 선택지도 실행하지 않는다. 실제 검증은 기존 Chapter1Dialogue가 처리한다.

결과는 {accepted,text,...}다. 기존 미매핑 제1장 경로의 accepted는 메모리 변경이며 영구 저장 완료가 아니다. P7의 승인된 메인 진행 route에 매핑된 경우 main.story_domain_action이 도메인 행동과 진행을 후보 세계에서 실행하고 저장 성공 후 함께 반영한다. 실패하면 둘 다 취소한다. 따라서 직접 어댑터 호출로 P7 저장 경계를 우회하지 않는다. 미매핑 경로의 저장 실패 안내·재시도는 기존 checkpoint 계약을 따른다. I01/I02/I05/I06/identity/결말을 임의 해금하지 않는다.

필수 테스트: 증거 미보유, 타인 소유, 뒤집힌 조합 중복, 생애 변경/지연, module off/on, 세라 검토 off/on, v23 복원, ENet 재접속. 예: test_inference_content.gd.

## 검증 명령과 배포 경계
```sh
GODOT_BIN=/Users/junheejang/Documents/Vestige/.tools/godot/Godot.app/Contents/MacOS/Godot python3 scripts/verify_rules.py
python3 scripts/run_p1f_enet.py --godot /Users/junheejang/Documents/Vestige/.tools/godot/Godot.app/Contents/MacOS/Godot --logs /tmp/vestige-content-qa
python3 scripts/run_content_life_enet.py --godot /Users/junheejang/Documents/Vestige/.tools/godot/Godot.app/Contents/MacOS/Godot --logs /tmp/vestige-life-qa
```
두 네트워크 runner는 같은 포트를 사용하므로 순차 실행한다. 모든 파일·인물은 합성 fixture다. 테스트용 life_authority_game의 생애 전환 RPC는 테스트 스크립트에서만 로드하고 production 장면에 넣지 않는다.
혼합 버전 클라이언트/서버의 조사·대화·추론은 지원하지 않는다. 갱신된 양쪽을 함께 사용한다. 일반 명령의 권한 확대, Steam 인증, 새로운 서사 구현은 별도 범위다. 인간의 실제 QA는 MANUAL_QA_CHAPTER1.md를 따른다.
