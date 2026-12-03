# P2 콘텐츠 어댑터 연결
2026-12-03 · codex/p2-content-adapter · 시작1264400, 구현 커밋6835a7e. 기준 회귀1148 PASS(Registry42 포함). 정본 docs/story-canon-recovery@ad3eea6.

## 목표와 분석
E01 last_promise 한 경로만 이관했다. 기존 콘텐츠 Registry의 register_batch/definition, ModuleRuntime의 register/enable/disable/shutdown, GameModule 인터페이스를 재사용한다. ModuleStore는 독립 Runtime용이며 E01 실제 상태의 소유자는 world.people[actor].story다. 기존 v23 WorldStore/Chapter1SaveContract가 유일한 영구 저장 경로다. 따라서 E01을 Runtime snapshot에 복제하지 않는다.
Chapter1Interaction.execute → Chapter1Bridge.inspect → Chapter1Investigation.inspect가 역할·생애·살아 있음·부재·지역·거리·중복 및 기존 이벤트 기록을 계속 담당한다. Chapter1Dialogue 세션과 N 수첩은 기존 코드 그대로다. 다른 조사·증거 보드·main_story는 이관하지 않는다.

## 새 계약과 파일
- content/interaction_content.gd: 기존 GameModule을 상속한 신뢰된 명령 어댑터. adapter_key, bind_authority, available, interact(world,actor,expected_life,target), read_state를 제공한다. 등록 전/비활성/클라이언트/잘못된 생애를 거부하며 읽기는 복사본만 반환한다. 역할은 조립 시 한 번 고정한다.
- content/content_binding.gd: 정적 build(definitions,adapters,role,test_mode=false). 기존 Registry로 승인/의존/참조 검증 후 실제 GameModule의 ID/adapter key/schema version/dependencies를 대조한다. 동일 인스턴스·재바인딩 거절. 새 비활성 Runtime에 위상 순서로 등록하고 성공 시 반환한다. 별도 Manager/Registry/Event Bus가 아니다.
- story/chapter1_diary_content.gd: 콘텐츠 모듈 ID chapter1.diary. 조사 ID는 기존 last_promise/E01 그대로, 새 증거 ID 없음. 기존 Interaction Adapter 호출과 E01 읽기만 수행한다. manifest는 ad3eea6 구현 대응표 E01을 출처로 한다.
- main.gd: 기존 inspect_chapter1에서 E01만 바인딩 어댑터로 분기한다. 요청 시 한 번 조립하고 Runtime을 자식 Node로 소유한다. 동일 모드에서는 재생성/재활성화하지 않는다. 역할 변경 때 기존 Runtime을 shutdown 후 재조립한다. 기존 E키 라우터와 N 수첩을 유지한다.
- tests/fixtures/synthetic_interaction_content.gd: 같은 어댑터를 상속하는 테스트 전용 콘텐츠. 기존 events에 합성 표식만 남기며 실제 증거/서사는 추가하지 않는다.

## 권한·생애·수명·오류
actor는 main의 로컬 identity 또는 서버 peers에서 나온다. 클라이언트가 보낸 actor/role/완료 상태를 사용하지 않는다. 어댑터는 요청 life와 현재 person.life를 비교한다. 상태 포인터를 저장하지 않으므로 새 world/새 생애에도 이전 인물의 Dictionary를 참조하지 않는다. read_state는 신뢰된 composition 전용이며 RPC가 아니다. 타인 비공개 snapshot은 기존 투영이 담당한다.
기존 chapter1_inspect RPC에는 요청 당시 life 필드가 없다. main은 현재 서버 life를 넣으므로 네트워크 지연 요청의 이전 생애 여부까지 판별하지는 못한다. 이번 직접 어댑터 stale-life 검사와 네트워크 replay 보호를 혼동하지 않는다. 해당 RPC 변경은 후속 계약 과제다.
비활성화는 Runtime.on_disable로 어댑터 접근만 닫고 기존 증거를 삭제하지 않는다. N은 남은 기록을 계속 보여준다. E01에는 과거 legacy rollback 플래그를 통한 우회가 없다. 수동 재활성화하면 저장된 증거를 그대로 읽으며 조사 중복 여부도 기존 규칙으로 판정한다.
이 어댑터는 Godot 입력/Signal을 추가 구독하지 않는다. 따라서 재활성화 시 중복 구독을 새로 생성하지 않는다. 기존 단일 E/command 경로를 사용한다. main이 tree에서 제거되면 자식 Runtime의 종료 계약으로 비활성화한다.
등록 실패는 {accepted:false,code}로 반환하고 부분 Runtime을 shutdown/free한다. 성공 전 어댑터는 bind되지 않는다. 어댑터 코드는 신뢰된 프로그램 코드이며 악성 플러그인의 외부 부작용을 롤백하는 sandbox가 아니다.

## 이벤트와 저장
interact는 외부 도메인 명령이다. 기존 조사 성공 시 person.events에 한 번 기록하고 {recorded,message}를 돌려준다. 기존 main의 checkpoint 흐름이 이어진다. recorded는 영구 저장 성공이 아니며 별도 Runtime receipt/event_committed를 허위 발행하지 않는다. 외부 세계 변이를 reducer에 넣지 않았다. 이 모듈의 Runtime 상태는 빈 Dictionary이며 세계 저장이 유일한 증거 상태 원본이다.
기존 Store의 검증·백업·버전은 변경하지 않았다. 저장 복원 후 새 Runtime/어댑터를 구성하여 v23 E01을 읽는다. 합성 파일만 검사했다. JSON 숫자 정규화는 기존 경로이며 비교 테스트도 int/float 의미값 기준으로 확인한다.

## 확장 절차와 증명 범위
이전에는 새 기능마다 main 입력 분기와 조사 규칙을 직접 연결했다. 이번에는 (1) 승인 manifest (2) InteractionContent 구현 (3) 신뢰된 build 목록에 인스턴스 제공 (4) 기존 Runtime 활성화 (5) composition에서 명령 전달 순서다.
합성 콘텐츠를 E01과 같은 build 배치에서 연결했고 Core/Registry를 수정하지 않았다. 실제 게임의 자동 타깃 탐색/모든 콘텐츠 UI 등록까지 범용화한 것은 아니다. 새 콘텐츠의 main 조립/라우팅 등록은 아직 필요하다.
Core 파일/Registry/기존 조사·대화/저장/RPC 시그니처는 변경하지 않았다. main의 E01 분기와 테스트만 기존 파일에서 수정했다. 미확정 결정/결말/메인 ACT I 병합 없음.

## 검증
신규 test_content_adapter.gd 44개, 기준1148 + 신규44 = 전체1192 PASS. 별도 ENet 검사 결과는 TEST_REPORT/validation/p2-content-adapter 참조.
미등록/비활성/잘못된 target/권한·생애, 기존 상태·메시지 동등성, 사실/추정/출처/시각, 중복 이벤트, 비활성 보존/N 표시, 재활성화, v23 재실행, 실제 사망→새 생애, 합성 확장, 바인딩 실패/불일치, E/N 경로와 중복 Runtime 생성 방지를 검사했다.
첫 집중 검사의 실패3건은 fixture에서 살아 있는 인물에 born을 호출한 것과 JSON int/float Dictionary 전체 비교였다. 실제 die→born 및 필드 의미값 비교로 수정 후 통과. sandbox CA 경고는 권한 허용 실행에서 재확인했다. 사람의 실제 플레이/화면 품질/릴리스 빌드는 미실행이다.

## 복구·잔여
복구는 main E01 분기를 이전 상태로 되돌리는 작은 코드 revert로 가능하다. 저장 이관/삭제 필요 없음. 다른 worktree/stash/main은 보존한다.
다음: 요청 생애를 포함한 네트워크 계약 검토, 콘텐츠 타깃 등록을 통한 main 분기 축소, 비활성 콘텐츠의 입력 안내 표현. 전체 챕터 이관과 스토리 확장은 별도 승인 범위다.

최종 ENet: fixture/primary/observer/reconnect PASS, script_error/packet_error 없음. 서버 종료 -15는 runner의 의도된 정리다. 추가 E01 검사 첫 실행은 부재 생활에 따라 관찰자가 일기 위치에서 이동해 거리 거절/시간 초과. 테스트 클라이언트가 movement RPC로 범위에 접근하도록 수정 후 서버 E01 발견·중복 검사 PASS. 초기 실패와 최종 성공을 validation/p2-content-adapter에 모두 보존했다.
