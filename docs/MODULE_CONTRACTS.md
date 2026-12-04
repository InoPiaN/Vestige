# Module Contracts
2026-11-23 · P0에서 고정한 최소 P1 계약. 기존 API를 일괄 대체하지 않는다.

## 상태와 소유권
| 상태 | 현재 소유자 | 목표 경계/수명 |
|---|---|---|
| time/world/시장·채집 등 공동 상태 | world.gd와 각 규칙 | World 서비스, 월드 수명 |
| 인물 hp/장비/직업 | world.people[id], 관련 규칙 | Player/Gameplay 서비스, 생애별 |
| 개인 story/evidence/inferences | chapter1 규칙, people[id].story | Investigation/Content 소유, life별 |
| notebook/cases/유품 | 기존 investigation 관련 모듈 | History/Investigation, 생애 이후 보존과 공개 권한 분리 |
| session/request_id/peer | main.gd | Network/Session, 연결 수명; 저장하지 않음 |
| panel/선택/렌더 | UI Nodes | 로컬 화면 수명; 서버 상태 아님 |
| P1 실험 모듈 상태 | ModuleRuntime 내부, 모듈 ID별 | 독립 runtime 인스턴스. 기존 world와 아직 연결 없음 |

다른 모듈 내부 Dictionary를 수정하는 대신 공개 명령·반환 결과를 이용한다. 이번 Runtime은 상태를 deep copy해서 전달/반환한다. 기존 코드 전체가 이미 이 원칙을 따른다고 주장하지 않는다.

## P1 최소 인터페이스
GameModule: module_id(), dependencies(), state_version(), initial_state(), valid_state(state), reduce(state,event), on_enable(), on_disable().
ModuleRuntime:
- register_module(module): 고유 ID, 의존 모듈 선등록, 초기 상태 검증. 등록 시 자동 활성화하지 않음.
- enable_module(id): 의존 모듈 활성 요구. 중복 활성은 부작용 없음.
- disable_module(id): 활성 의존자가 있으면 거부. 상태/중복 처리 이력 보존.
- unregister_module(id): 비활성이고 참조 의존자가 없는 경우만. 제거는 명시적 상태 삭제이므로 일반 비활성화와 구분.
- dispatch(id,event): 신뢰된 single/server Runtime만 변이, 활성 모듈에 전달. client는 거절. 호출자가 payload에 권한 값을 넣어도 무시.
- state_for(id): 복사본만 반환.
- snapshot()/restore(data): 모듈 envelope 복사/검증. restore는 비활성 상태에서만 전체 검증 후 원자적으로 적용. 모르는 모듈/미래 포맷·다른 state_version은 거부; 데이터를 버리거나 자동 다운그레이드하지 않음.
- shutdown()/tree exit: 역순 비활성/정리. Signal 수신자는 Godot 객체 수명 또는 명시적 disconnect로 해제한다.

등록 시 ID·의존성·버전 메타데이터를 고정한다. 변경하려면 비활성화·등록 해제 후 새로 등록해야 한다. 모듈 코드는 신뢰된 프로그램 코드이며 악성 플러그인을 격리하는 sandbox가 아니다. JSON 깊이는64로 제한한다.
모듈 ID는 비어 있지 않은 영구 문자열, 버전은 양의 정수. 중복/자기 의존/누락 의존은 거부한다. 선등록 요구로 순환 의존을 만들지 않는다.

## 이벤트/Signal
event={id:String, type:String, payload:Dictionary}. 이것은 검증된 도메인 이벤트를 적용하기 위한 실험 계약이지 외부 RPC 패킷이 아니다. actor_id/life/location/권한 검증은 P2 어댑터가 실제 서버 상태로 확인해야 한다.
reduce는 자기 상태 복사본과 이벤트 복사본을 받아 {accepted:bool,state:Dictionary}를 반환한다. 거절/잘못된 결과는 기존 상태를 바꾸지 않는다. 외부 I/O·다른 모듈 호출은 reducer에서 하지 않는다.
적용 성공 후 event_committed(module_id,event_id,event_type) Signal을 발행한다. payload/내부 상태를 Signal로 공유하지 않아 수신자의 Dictionary 수정이 다른 수신자에게 전파되지 않는다. 별도 전역 이벤트 버스·Autoload는 만들지 않는다.
중복 키=(module_id,event.id). 성공한 ID만 저장하고 재전송은 거부한다. 실패는 재시도 가능. 1024개 한도에 도달하면 새 이벤트를 명시적으로 거절하며 과거 ID를 조용히 버리지 않는다. 장기 저널/체크포인트 압축은 P3 작업이다. Signal 수신 중 재진입 dispatch/생명주기 변이는 거절한다.

## 저장 envelope 및 제한
실험용 {format_version:1,modules:{module_id:{state_version:1,state:{...},processed_event_ids:[...]}}}.
유한 JSON 값만 허용하며 Object/Callable/Vector2/NaN/비문자열 key는 거부한다. 실제 월드 파일에 쓰지 않는다. disabled 모듈도 snapshot에 남는다. 상태 버전이 달라지면 모듈별 명시적 migrator를 먼저 설계해야 한다.
모듈 활성 상태는 실행 구성의 책임으로 자동 복원하지 않는다. restore는 모든 등록 모듈이 명시되어야 한다. 누락/알 수 없는 모듈은 fail closed; 원본 envelope는 호출자가 보존한다.

## 기존 규칙을 재사용할 경계 (아직 제안)
- 입력 의도→Interaction 서비스: E 시설/조사, T NPC, N 수첩 우선순위를 보존.
- Chapter1 bridge를 content adapter로 유지, 공통 Investigator가 발견/추론 상태 계약을 소유하도록 순차 분리.
- Store는 안전한 파일 I/O를 유지하고 모듈 validator 등록을 composition root로 이동. Core에 Chapter1 이름을 넣지 않기.
- Network adapter는 peer→actor를 해석, 신뢰된 명령만 서비스 호출, 공개 snapshot을 생성. 새 Runtime의 client 거절은 인증/인터넷 보안을 대체하지 않는다.
- UI는 결과를 구독하되 규칙 변경은 요청 경로로만. PNG 교체는 Resource 매핑만 바꿔야 하며 현재 procedural art 전체 교체는 P6이다.

## 엔티티/컴포넌트 경계 (설계, 어댑터 미구현)
공개 content_id(정의), entity_id(월드 내 개체), life_id(생애), peer_id(일시 연결)를 구분한다. world_id+entity_id로 월드 간 오인 참조를 방지하고, 사망 기록은 life_id를 보존한다. Node instance ID나 peer ID를 영구 식별자로 저장하지 않는다. 기존 life/room/token 필드를 즉시 이름 변경하지 않고 P1-B에서 변환 어댑터로 매핑한다.
기능 확장은 Godot 자식 Node/RefCounted 서비스로 구성하고 소유자 해제 시 구독과 자원을 정리한다. 이번 Runtime 모듈 ID는 엔티티 ID가 아니며 단일 모듈 내부 다수 인물 상태의 분할·권한 계약은 아직 구현하지 않았다.

## P1-B 구현된 콘텐츠 어댑터
chapter1_interaction_adapter.candidate(world, actor)는 조회 전용 {target_id,can_collect} 또는 {}를 반환한다. execute(world,actor,target,role,expected_life)는 기존 규칙을 호출하고 {recorded,message}를 반환한다. actor/role은 신뢰된 composition root가 공급한다. recorded는 메모리 변화이며 영구 저장 완료/이벤트가 아니다. main의 inspect_chapter1이 싱글과 서버를 연결하고 로컬 롤백 스위치를 소유한다. 기존 네트워크 명령에는 요청 시점 life가 없다는 한계가 있다. 상세: handoffs/core-interaction-adapter.md.

## P1-C 저장 시도 상태 (구현)
SaveCheckpoint.attempt(world,path,role,writer)는 single/server에서 기존 writer(world,path)의 bool 결과를 반환하고 경로별 pending을 갱신한다. client/빈 월드/빈 경로는 writer 호출 전 거부한다. pending(path)는 마지막 실패 상태이며 일반 dirty flag/영구 이벤트가 아니다. main은 실행 월드의 모든 기존 저장 호출을 이 경계로 통일한다. 싱글 재시도는 현재 상태만 checkpoint하며 도메인 행동을 반복하지 않는다. 상세 및 멀티 안내 제한: handoffs/core-save-status.md.

## 현재 ENet 송신 경계
서버 시작 시 SceneMultiplayer.server_relay=false. 플레이어 목록은 world snapshot, 전송 연결은 client↔server로 구분한다. 서버 응답은 등록 peer/실제 ENet CONNECTED/활성/채널 할당을 확인한다. 저장/RPC 인자 변경 없음. 상세: handoffs/enet-disconnect-fix.md.

## 독립 모듈 파일 저장 (실험 구현)
Runtime.accepts_snapshot(data)는 비변이 검증, can_checkpoint()는 신뢰된 single/server 역할과 재진입 여부를 확인한다. ModuleStore.save(runtime,path)는 기존 파일의 호환성과 새 snapshot을 검증하고 staging 후 교체한다. ModuleStore.restore(runtime,path)는 모듈 등록 후 비활성 Runtime에만 복원한다. 누락/손상/미래 파일은 거부하며 원본을 보존한다. 활성 설정은 자동 복원하지 않는다. production v23 sidecar로 사용하지 않는다. 상세: handoffs/core-module-persistence.md.

## 월드+모듈 envelope (구성 계층 실험)
WorldModuleBundle은 기존 v23 validator와 Runtime validator를 주입 없이 구성 계층에서 결합한다. 새 디렉터리로만 export하며 기존 경로에 쓰지 않는다. 전체 검증/비활성 Runtime 복원 성공 후에만 반환 world를 채택한다. 활성 모듈/누락·미등록·미래 모듈은 거부한다. production 자동 저장에는 미연결. 상세: handoffs/world-module-bundle.md.

## ACT I 결합 계약 — 2026-11-28
상태: IN_PROGRESS. 현재 chapter1 상태 소유권은 유지한다. 별도 후보 main_story_contract/director는 개인 상태 검증·조건부 이벤트·중복 방지·공개 snapshot 재사용 후보이며 현재 브랜치에 없다. 두 story 저장 영역의 관계를 확정하기 전 자동 병합/동시 기록을 하지 않는다.
후속 어댑터는 신뢰된 실행 역할과 actor/life/room/거리/세션을 검사하고, 임의 클라이언트 이벤트 ID를 받지 않아야 한다. 이벤트 성공과 영구 저장 성공은 구분한다. 모듈 비활성 시 상호작용과 대화도 접근을 거부해야 하며 기존 저장 데이터를 삭제하지 않는다. 실제 활성/비활성·저장 통합 검증은 후속이다.
새 NPC/증거/장소 이름은 Content에 두고 Core에 넣지 않는다. 정적 리터럴 경계는 `scripts/verify_core_boundaries.py`로 검사한다. 이것은 런타임 권한/동적 참조/데이터 무결성 검사 대체가 아니다.
아트는 Presentation의 논리 키 매핑으로 연결한다. 서버 상태/저장에 Texture 인스턴스나 파일 경로를 저장하지 않는 방향이며 manifest/로더는 아직 제안이다. [아트 파이프라인](ASSET_PIPELINE.md) 참조.

## 콘텐츠 등록 기반 (2026-12-03)
content/content_registry.gd는 Core 밖에서 승인 정의, 정수 버전 의존, 유형 참조를 배치 검증한다. 기존 ModuleRuntime/Store를 대체하지 않는다. 등록 결과는 새 ID의 위상 순서이며 실행/활성/저장을 하지 않는다. 합성 테스트에서 기존 Runtime으로 바인딩한다. [실제 스키마와 보류 경계](handoffs/content-registration-foundation.md).

## P2 기존 콘텐츠 연결 (2026-12-03)
InteractionContent는 GameModule의 수명만 재사용하며 실제 도메인 상태는 world.people[actor]에 남긴다. ContentBinding.build는 승인 registry 결과와 adapter ID/key/schema/dependencies를 대조한 비활성 Runtime을 반환한다. E01은 기존 조사 어댑터에 위임하고 신규 Signal/입력 버스를 만들지 않는다. recorded는 도메인 메모리 변화이며 Runtime receipt/영구 저장 완료가 아니다. [권한·상태 소유·저장·오류 계약](handoffs/p2-content-adapter.md).

## P3 조사 권한·대상 계약
main.command(kind,value,request_life='')에서 조사 요청은 서버 peer→actor→현재 life와 대조한다. 빈 값/다른 생애는 domain 호출 전 거절. 로컬 inspect 호출의 두 인자 호환은 유지한다. InspectionTargets는 기존 Registry 결과에 대해 위치·거리·소유·adapter·priority·source·precondition 메타데이터를 검증하는 정적 도우미다. 별도 Registry/Bus 없음. [우선순위·선행 조건·비활성·오류/저장 계약](handoffs/p3-life-target-registration.md).

## P4 대화·추론 콘텐츠 유형
DialogueContent는 기존 GameModule/InteractionContent를 상속하고 open/choose로 신뢰된 세션의 actor/token/life/expiry/choice를 검사한다. 발급·보관은 main이며 세션은 저장하지 않는다. InferenceContent는 combine의 역할/활성/life를 검사하고 기존 Bridge/보드로 위임한다. optional review_content는 대화와 추론의 독립 비활성화를 지원한다. 실패 반환은 기존 대화{} / 보드 accepted,text를 유지하며 물리 요청에는 status 분류를 추가했다. [가이드](CONTENT_AUTHORING_GUIDE.md) 및 [P4 범위](handoffs/p4-chapter1-content.md) 참조.
