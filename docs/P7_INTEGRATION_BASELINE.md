# P1~P7 누적 개발 기준점 — 2026-12-08

P7 구현·검증 기준 `codex/p7-story-game-integration@4c48ac1`. 이 문서는 후속 P7-G 문서 커밋에 포함된다. 작업 트리 내 증거 기준이며 원격 fetch/push/PR/main 병합은 수행하지 않았다.

## 계보와 범위
`efe8a72`(콘텐츠 P1 이전 기준) → `1264400` P1 → `2f3a2a6` P2 → `4f57299` P3 → `60136a0` P4 → `31424c0` 표시 QA 수정 → `d021c12` P5 → `dc80dcb` P6 → P7.

| P7 작업 | 커밋 | 상태 |
|---|---|---|
| A 선택적 v23 원자적 저장 | c1c3a32 | 검증 완료 |
| B 생애별 권한·본인 투영 | b6ae481 | 검증 완료 |
| C 실제 상호작용 결과 연결 | 1c53045 | 검증 완료, 제작용 승인 매핑0 |
| D N 수첩 표시 | 5deaa8f | 자동/실제 렌더 검증 완료, 사람 QA 미실행 |
| E 제품용·개발용 진입 계약 | 542ded3 | 검증 완료, 완료증명 발급자 보류 |
| F 회귀·ENet·QA 준비 | 4c48ac1 | 자동 검증 완료 |
| G 누적 기준점/백업 계획 | 이 문서 포함 커밋 | 문서화 완료 |

[전체 커밋 목록](validation/p7/p1-p7-commits.txt), [누적 변경166파일](validation/p7/p1-p7-changed-files.txt), [P7 변경25파일](validation/p7/p7-changed-files.txt)은 모두 **P7-F까지**의 스냅샷이다. P7-G의 감사/가이드/인계 문서 변경은 별도이며 실행 코드 변경은 없다.

## 기존 Core 개발과 구분
로컬에 캐시된 origin/main은 `0647798`, 현재 계보의 merge-base도 동일하다. 최신 원격 상태라고 주장하지 않는다. origin/main→efe8a72 사이 기존 Core 개발에서 module_runtime.gd/module_store.gd 변경이 있었다. **콘텐츠 P1~P7 구간 efe8a72→4c48ac1의 desktop/core 변경은0**이다. main 대비 누적 Core 변경까지0이라는 뜻이 아니다.

P7은 main.gd에96줄 추가/13줄 변경·삭제, world_store.gd에 선택적 검증 호출1줄을 추가했다. main은 기존 입력·인증·snapshot·N수첩·접속의 구성 지점이므로 필요한 최소 연결을 담당한다. Core에서 특정 인물/증거/장 이름을 참조하지 않는다. 별도 Manager/Autoload/Event Bus 없음.

## 검사 기준
| 구간 | 신규 | 전체 |
|---|---:|---:|
| P1 이전 | — |1106|
| P1 등록 |42|1148|
| P2 어댑터 |44|1192|
| P3 생애/대상 |50|1242|
| P4 콘텐츠 |78|1320|
| 표시 QA 수정 |12|1332|
| P5 |91|1423|
| P6 |80|1503|
| P7 |69|1572|

누적 신규466개(표시 QA12 포함). 현재1572 PASS는 실제 전체 재실행 결과. P7 실제 main ENet, 기존 P5 ENet, 기존 제1장 ENet PASS. 실제 창 캡처2장 확인. 사람 P5/P6/P7 QA 미실행. [증거와 한계](handoffs/p7-story-game-integration.md).

## 저장·RPC 호환성
- 세계 버전23 유지, 선택적 story_archive가 없는 구 저장 허용. 기존 Chapter I/P5 상태를 병합하거나 이관하지 않는다.
- story_archive는 revision+Runtime snapshot이며 현재 actor/life별 이벤트/선택/정의 버전을 보존한다. 현재 장/완료/지식은 승인된 정의로 재계산한다. 새 생애 자동 승계 없음.
- 후보 세계의 도메인 행동과 진행을 함께 staging/backup 저장한 뒤 적용. 실패하면 완료/증거/진술을 반영하지 않는다. 기존 자동저장은 같은 선택적 상태를 보존한다.
- 모듈 집합/정의 버전 이관은 미구현: 불일치는 삭제·초기화 대신 해당 진행 차단. 이전 실행본으로 신규 진행 데이터를 편집하는 역방향 호환은 검증하지 않았다.
- 기존 command/register_player/조사·대화 요청 인자는 유지. 새 authority-only 접속 거절 RPC 및 snapshot.story_view가 추가되어 동일 버전 클라이언트/서버 배포가 필요하다. 원본 story_archive/legacy main_story는 네트워크에서 제거.
- 제품용 서버는 신뢰된 완료증명 발급자가 없으므로 거절. 에디터 개발용은 기존 ENet 유지. 클라이언트 완료 주장·로컬 파일은 서버 권한 증명이 아니다.

## 콘텐츠 추가 절차
1. 정본 승인된 정의/안정 ID/버전 및 출처 준비. 미승인 구간은 차단.
2. story_game_content.entries에 정의·표현·명시적 route를 추가. 기존 세이브에 모듈을 추가할 때 별도 이관 계획이 필요하다.
3. route는 검증된 investigation target, dialogue NPC:choice, evidence 정렬된 ID쌍, record action을 고정 scene/choice로 연결. 실제 게임 호출부는 서버가 인증한 actor/life를 사용한다.
4. 임의 클라이언트 scene 완료 RPC 금지. 새 이벤트 종류가 필요하면 기존 도메인 권한 검사 이후 작은 연결만 추가한다.
5. 저장 실패/복구·중복·생애·비활성·비공개·실제 ENet·N수첩 검증. 합성 정의는 tests에서만 주입한다.
6. 제품용 멀티 해금은 별도의 grants_multiplayer_entry 승인 및 서버가 신뢰할 완료증명 설계 이후에만 적용한다.

## 원격 백업 및 통합 계획 — 미실행
백업 대상은 `codex/p7-story-game-integration`의 최종 HEAD다. P1~P7이 모두 조상으로 포함되므로 먼저 이 브랜치 하나를 백업하면 누적 구현을 보존할 수 있다. 원본 P5/P6 및 설계/정본 브랜치는 삭제하지 않는다.

사용자 승인 후에만:
1. git fetch origin으로 실제 원격 변경을 확인하고 로컬 변경/작업트리/스태시를 다시 기록한다.
2. 해당 작업 브랜치를 fast-forward 가능한 새 원격 브랜치로 push. force push 금지.
3. 별도 통합 브랜치에서 최신 main과 비교. 충돌 예상 지점 main.gd/world_store.gd/docs의 실변경을 검토한다. 현재 원격을 확인하지 않았으므로 무충돌 병합을 보장하지 않는다.
4. 기존 Core 누적 변경과 콘텐츠 변경을 분리해 검토하고 전체 회귀/ENet/사람 QA 후 병합 승인 요청. 이번에는 main 직접 수정/병합 없음.

사용자 저장/스태시/다른 작업트리는 보존한다. 출시 빌드/이전 실행 파일 삭제/Steam 배포는 수행하지 않았다.
