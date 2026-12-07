# P6 메인 스토리 진행 — 2026-12-07
기준 d021c12 /1423 PASS, 브랜치 codex/p6-story-progression. P5 사람 QA 미실행 상태를 유지한다. 기존 사용자 저장/스태시/타 작업트리 보호, push/main 병합 없음.

## P6-A 분석 완료
| 브랜치 | 확인 HEAD | 실제 범위 |
|---|---|---|
| feature/main-story-state-contract-v1 | 59544aa | person.main_story의 선택적 schema1, current_act1~5, 사건/지식/결정/관계 및 특정 인물 엔딩 필드. Store 미연결 |
| feature/main-story-director-v1 | 3eba79d | apply_event의 선행 사건/지식/중복/현재막 검사 후 변이, 명시적 advance_act |
| feature/main-story-act1-foundation-v1 | 961c7f1 | 길표식 정의·증거 텍스트·세라 조건부대사, main snapshot의 타인 main_story 제거 |
| feature/main-story-waymarker-interaction-v1 | 9235e4a | 좌표3,16/반경1.25, 서버·싱글/생애/지역/거리 검증, main E/N 경로와 증거 생성 |

main_story_contract/director/snapshot 및 브랜치의 foundation/ACT I/waymarker 문서를 git show로 확인했다. 전체 브랜치 병합 없음. 과거 문서의 정본 확정 주장은 현 승인 근거를 대신하지 않는다. 길표식 텍스트의 '과거 탐사 수첩 기호와 일치'·주인공 과거 경로·세라 발화는 이번에 활성화하지 않는다.

### 재사용·중복·충돌 판단
- MainStoryDirector의 '모든 선행조건 확인 후 한 번만 변이'와 Contract의 flags/정확한 정수/비파괴 초기화 원칙을 동일 파일명의 범용 schema2 구현으로 발전시킨다. 고정1~5막과 인물별 엔딩 enum을 새 진행 코드에 이식하지 않는다. 코드 출처를 파일에 명시한다.
- 기존 ContentRegistry는 정의 ID/참조/의존 등록, Binding/Runtime은 모듈 수명/역할 담당. 스토리 그래프 검증은 장·장면의 콘텐츠 의미만 추가하며 Registry/Manager/Event Bus를 새로 만들지 않는다.
- P4 InteractionContent의 actor/life/권한·활성 검사를 재사용. P5 원장과 main_story/Chapter I 상태는 서로 변환하거나 병합하지 않는다.
- 기존 branch main.gd를 반입하면 P4/P5 RPC·세션·snapshot 변경과 충돌한다. main은 새 저장 투영/허브 진입 계약에 필요한 작은 연결만 검토한다.
- 저장은 별도 선택적 story_progress 네임스페이스에 actor/life/storyID별 상태를 보존한다. old person.main_story schema1은 자동 이관하지 않는다. 새 schema 형식과 정의 버전이 맞지 않으면 원본 보존/거절. 과거 main_story도 타인 snapshot에서 삭제하는 기존 helper 원칙을 재사용한다.

### 이후 단계 및 위험
B 범용 그래프·기존Director 일반화 + 합성검사 / C 프롤로그~ACT V~에필로그의 blocked 개발 카탈로그 / D 길표식 비활성 연결 검토 / E 싱글 완료·허브 인계 계약 / F 전체 회귀·실제ENet·가이드.
범위 밖: 승인 없는 원문/결말/정체/캐릭터 이전, P5 실내맵/운반/최종아트. 실제 스토리는 미승인 장면을 완료/노출하지 않으며 합성 장면은 test_only다. 새 허브 진입은 완료 검증 후 인터페이스만 제공하고 기존 ENet 검증/직접 개발서버 경로와 구분한다. 인계 payload는 기록/칭호/반응의 승인된 ID 후보만 포함하며 아이템/재화/캐릭터 직접 이전 없음.

## P6-B 구현 및 관련 검사
38개 합성 검사 PASS (`test_story_progress.gd`). 기존 Contract/Director의 선행 검사 원칙을 schema2 그래프로 일반화했다. chapter.required 완료 시 다음 장, 마지막 승인 장 완료 시 complete를 투영한다. 선택은 장면당 한 번이며 저장된 events를 순서대로 재검증하여 완료 플래그 위조를 거부한다. 그래프 정의는 신뢰된 구성 데이터, submit 호출은 인증된 서버의 완료 이벤트 경계다. 임의 클라이언트 scene ID를 이 메서드에 전달하는 RPC는 제공하지 않는다.

상태 소유자는 기존 Runtime이며 people→actor→life별 event 목록을 소유한다. InteractionContent가 활성/역할/현재 생애를 검사한다. Registry에 승인된 장/장면 및 선행 참조를 등록한다. 비활성화는 상태를 지우지 않는다. 오류는 bool/accepted=false와 Director reason으로 전달한다. 버전 불일치/잘못된 이벤트 순서는 reject_preserve다.

분석 시 검토한 v23 story_progress 필드는 아직 추가하지 않았다. 미승인 실제 장면이 없는 상태에서 게임 저장/RPC를 먼저 확장하지 않고, 기존 ModuleStore의 합성 파일로 지속성 계약을 검증했다. 따라서 게임 자동저장 통합/공개 snapshot 연결은 미구현이며 본 단계의 저장 검사를 실제 게임 저장 연결 완료로 해석하지 않는다. 기존 Chapter I/P5/v23 및 main 변경0. ModuleStore의 기존 단일 writer/백업·fsync 미지원 제한도 유지한다.

## P6-C 개발 골격
프롤로그→ACT I~V→에필로그 7개 장과 각 1개 placeholder를 개발 카탈로그에 선언했다. 모든 실제 장은 blocked이며 정본 장면 원문/엔딩을 포함하지 않는다. 실제 게임 조립 목록에 미등록. 승인된 공개 장면 심볼도 0개다. 별개의 test_only 복사본으로 7회 전환과 전체 완료를 검증했으며 카탈로그 원본은 변하지 않는다. 관련 검사19 PASS. 기술 ID는 정본 증거 ID가 아니다.

## P6-D 길표식 검토
[연결 검토](../design/P6_WAYMARKER_CONNECTION.md) 완료. 위치/권한/입력 계약 재사용 가능, 승인되지 않은 관찰 문구 때문에 활성화 보류. Core/main/기존 target 조립 변경 없음.

## P6-E 싱글 완료 / 허브 연결 계약
`story_completion_contract.gd`는 활성 single 권한·현재 actor/life·정의 버전·재검증된 최종 완료만 허용하는 **로컬 eligibility 인터페이스**다. test_only 콘텐츠의 완료는 거부한다. 14개 관련 검사 PASS. 실제 허브 접속이나 네트워크 인증 토큰을 발급하지 않으며 기존 개발용 ENet 접속 메뉴는 변경하지 않았다. 따라서 출시용 '모든 멀티 진입점 차단'은 아직 구현 완료가 아니다. 서버가 신뢰할 완료 증명과 실제 허브 경로를 연결할 때 필수 적용해야 한다.

기록/칭호/NPC 반응은 빈 ID 목록을 가진 proposal이며 실제 이관 없음. 캐릭터·아이템·재화 전송 없음. 클라이언트가 보낸 eligible=true를 서버가 신뢰해서는 안 된다.

## P6-F 최종 검증 및 상태 (2026-12-07)
- 기존1423 + 신규80 = **1503 PASS**, FAILURES []. 신규는 진행47/전체 골격19/완료계약14. P6-B 최초38에서 필수 분기 충돌/복수 콘텐츠 격리 등9개 보강.
- 실제 P6 ENet: 두 클라이언트(본인/관찰자), 위조 생애 거절, 중복 receipt, 서버 재시작/재접속, 생애 변경 및 이전 생애 보존 PASS. 별도 합성 프로브이며 실제 게임 RPC 연동 완료 아님.
- 기존 P5 실제 ENet: 두 클라이언트/서버 재시작/재접속/생애 변경 PASS. 기존 Chapter I는 전체 Godot 회귀로 확인. 이번 Chapter I 전용 ENet 별도 재실행은 하지 않음.
- 검증 기록: [Godot](../validation/p6/godot-regression.txt), [P6 ENet](../validation/p6/story-enet.json), [P5 ENet](../validation/p6/p5-enet.json).
- 실제 사람 QA 및 GUI 실행: NOT_RUN. P5 사람 QA도 기존 NOT_RUN 유지. 화면 변화/빌드 없음.
- Core/main/world/world_store/Chapter I/P5 기존 코드 변경 **0파일**. 저장 형식 v23 및 production RPC 변경 없음. 신규 스토리 코드5파일, fixture/검사/ENet runner, 문서만 추가/수정.
- [작성 가이드](../STORY_CONTENT_AUTHORING.md): 파일별 추가 절차, 상태 소유/권한/저장/비활성 계약, 보존·실패 한계.

### 작업 단위/커밋
A 분석9764455 / B 구현2a6a623 / C 차단골격335266a / D 길표식검토37a01a2 / E 완료계약ab7f8ed / F 검증·가이드(이 기록 포함 커밋).

### 완료 범위와 남은 작업
A 검증 완료, B 콘텐츠 계층 구현·합성 지속성 검증 완료(실제 v23 연결 미구현), C 개발 골격 검증 완료, D 검토 완료·활성화 보류, E 로컬 계약 검증 완료(실제 접속 제한/허브 미구현), F 자동 검사 완료·사람 QA 미실행.

미확정: 길표식 수첩 기호/주인공 과거 관계, 각 막의 구체적 장면/완료조건/분기/결말, 계승 대상 ID, P5 후속 미승인 결정. placeholder를 출시 장면으로 해금하지 않는다.

다음 구현 가능 범위: (1) 승인된 최초 메인 장면과 기존 콘텐츠의 완료 조건 매핑, (2) Runtime 진행을 기존 v23 후보 세계와 함께 저장하는 원자적 연결 및 snapshot 본인 투영, (3) 기존 상호작용의 서버 검증 후 고정 장면 이벤트 연결, (4) 실제 허브를 도입할 때 서버 신뢰 완료증명/접속 제한. 이 작업들이 없으므로 '실제 전체 메인 스토리 플레이 가능'이라고 보고하지 않는다. 기존 개발 접속 메뉴는 보존했다.

보존: root/다른 worktree/스태시/사용자 저장 변경 없음. push/main 병합 없음. 되돌리기는 P6 커밋을 역순 revert하면 되며 사용자 저장 이관이나 복구 작업은 필요 없다.
