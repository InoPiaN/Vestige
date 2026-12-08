# P7 실제 게임 통합 — 2026-12-07
기준 codex/p6-story-progression@dc80dcb /1503 PASS. 작업 codex/p7-story-game-integration. 사용자 저장/스태시/타 worktree 보존. push/main 병합 금지.

## 변경 전 영향/복구 계획
- P5 RecordArchive.commit의 후보 world 저장→성공 후 적용 원칙 재사용. 별도 sidecar/Manager/Core 추가 없음.
- v23의 선택적 story_archive에 기존 Runtime snapshot + revision 저장. 없는 구버전 저장은 유효. 물리 저장은 World.save_world→WorldStore.replace의 staging/backup 재사용.
- WorldStore에는 선택적 스키마 검사 1개 연결. 정의/버전/그래프 의미 검사는 신뢰된 콘텐츠 조립 목록으로 Runtime 복원 시 검증. 미등록/불일치 상태를 초기화하거나 삭제하지 않음.
- main은 인증된 기존 조사/대화/기록 결과, 본인 snapshot 투영, N수첩, 서버 진입 정책의 최소 연결점 변경. 클라이언트가 임의 scene 완료를 제출하는 RPC 추가 금지.
- 실제 승인 장면 매핑은 현재 없음. Chapter I/P5를 메인 필수 조건으로 지정하지 않음. 합성 매핑은 tests fixture에서만 주입.
- 실패하면 기존 world/파일을 유지하고 재시도 가능. 이전 생애 상태 보존, 새 생애 자동 승계 없음. 기존 저장 백업 계약/fsync 제한 유지.
- 복구는 단위별 revert. story_archive가 있는 파일을 이전 버전으로 실행해 진행을 수정하는 것은 지원하지 않음; 통합 전 실행 파일은 그대로 유지.

## P7-A
선택적 story_archive(schema1/revision/Runtime snapshot)를 v23에 추가. 현재 장/완료/분기는 schema2 이벤트와 등록 정의로 재계산하며 모순될 수 있는 중복 캐시를 저장하지 않는다. 개인 지식은 승인된 정의의 완료 이벤트에서 투영할 수 있도록 하며 미승인 지식은 생성하지 않는다.
실제 World.save_world/load_world, 실제 staging 실패, backup 복구, 구 v23, 중복·생애·버전 불일치 20검사 PASS. main 입력 연결은 다음 단계. 공통 Core 변경0. 모든 기존 세계 저장에서도 optional validator가 실행된다.

## P7-B
기존 인증 peer→actor/요청 life 검사는 유지. 새 범용 완료 RPC 없음. main.send_snapshot은 본인용 story_view를 만든 뒤 raw story_archive 및 legacy main_story를 제거한다. 기술 ID/다른 생애/미발견 지식은 표시 투영에 포함하지 않는다. enabled=false는 저장을 유지하고 새 완료/목표를 차단한다. 관련9검사 PASS. main 변경 근거는 기존 snapshot 경로의 개인 정보 경계 연결이다.

## P7-C
main의 실제 조사/E, 인증 대화 선택, 증거 조합, 기록물 열람 결과에 고정 route 매핑 연결. 범용 scene/choice RPC 없음. 미매핑 Chapter I/P5는 기존 동작 그대로. 매핑이 있으면 도메인 행동도 후보 world에서 실행하여 증거/대화/진행이 함께 저장되며 실패 시 모두 취소한다. 검증된 대화 선택 키→고정 branch choice 매핑을 사용하고 클라이언트 선택으로 임의 장면을 지정하지 않는다.
합성 연결은 tests/fixtures/story_network_game에서만 주입. production route 0개이며 Chapter I/P5가 ACT I 선행 조건이 되지 않는다. 실제 main 경로17검사 PASS(거리/세션/저장 실패, E/NPC/조합/열람, 브란 회상 비저장). 저장 JSON 숫자가 float로 복원되는 정상 특성 때문에 원본 int 사전 직접 비교 테스트를 JSON 정규화 비교로 수정했다.

## P7-D
기존 N 수첩 하단에 이야기/현재 확인 가능한 목표/완료 행동/확인한 지식/스포일러 없는 차단 안내 추가. 별도 키·패널 없음. 승인된 presentation 데이터만 표시하고 미래 목표/개발 ID/raw state는 숨김. 제작용 승인 매핑이 없으므로 현재는 중립 안내만 표시. 헤드리스 실제 UI 객체6검사 PASS; 사람 QA가 아님.

## P7-E
실제 connect_world/register_player에 제품용 로컬 완료 검사 및 서버 verifier 경계 연결. 별도 grants_multiplayer_entry 승인 지정이 있는 콘텐츠만 로컬 진입 조건이 될 수 있다. 서버 verifier는 구현되지 않은 완료증명 발급자를 대신해 항상 false: 클라이언트 look JSON/완료 사전을 신뢰하지 않는다. 실제 허브/엔딩/재화 이전 없음.
Godot 에디터 실행은 development 경로(메뉴 '개발 서버 접속'), export 실행은 product 기본값. 에디터에서도 --product-multiplayer로 제품 거절 경로 검사 가능. exported 게임에서 클라이언트 플래그로 개발 우회 불가. 기존 ENet 프로브는 editor 환경을 사용한다. 검사12 PASS. 새 거절 안내 RPC는 동일 버전 클라이언트/서버가 필요하며 register_player 인자 계약은 유지한다.

## P7-F 최종 검증
- 기준1503 + 신규69 = **1572 PASS**, FAILURES []. 저장20/권한투영9/실제게임행동18/UI6/진입16. 완료된 변경 없는 대사 재열람은 허용하면서 중복 진행/보상을 막는 회귀1개 및 멀티 지정/사망/생애4개를 마지막으로 보강했다.
- 실제 P7 main RPC/자동저장/서버 재시작/클라이언트 N/두 클라이언트/생애 변경/제품용 위조 완료 거절 PASS. 합성 정의만 test subclass로 주입, 기존 command/register_player 경로를 사용했다.
- 기존 P5 실제 ENet PASS, 제1장 P1-F 실제 ENet PASS. 각각 독립 임시 월드. 동일27180 포트를 쓰므로 순차 실행.
- 실제 Godot OpenGL 창에서 수첩 before/after2장 캡처·확인. [조사 전](../validation/p7/notebook-before.png), [조사 후](../validation/p7/notebook-after.png). 합성 스토리임을 화면에 표시.
- [회귀](../validation/p7/godot-regression.txt), [P7 ENet](../validation/p7/game-enet.json), [P5 ENet](../validation/p7/p5-enet.json), [제1장 ENet](../validation/p7/chapter1-enet.json).
- 사람 QA NOT_RUN. [분리된 실행 명령/체크리스트](../MANUAL_QA_P7.md) 준비. 수동 실행기 자체의 사람 조작은 미검증. 기존 실행 파일 재빌드/삭제 없음.

## 현재 범위와 한계
- 실제 연결: 기존 v23 자동저장/복원, 검증된 조사·대화·조합·열람의 원자적 이벤트 전달, 본인 snapshot 투영, N수첩, 실제 제품용/개발용 접속 경계.
- 실제 활성화된 메인 장면 **0개**: 정본 승인된 main 장면과 행동 매핑이 제공되지 않았기 때문. 제1장/P5는 그대로 이용 가능하며 메인 ACT I에 강제 편입하지 않았다.
- 저장에는 현재 장/완료/분기/지식의 근거인 버전별 이벤트를 보존하며 화면 상태는 재계산. 임의 완료 플래그/중복 캐시 없음. 완료 이벤트 자체는 보상 발급기가 아니며 새 보상을 추가하지 않았다.
- 콘텐츠 버전/모듈 목록 변경 시 자동 이관 없음. Runtime.restore는 정확한 등록 구성과 버전을 요구하므로 진행이 있는 월드에 새 모듈을 추가하려면 별도 승인된 이관이 필요하다. 불일치 archive를 지우지 않고 진행을 차단한다.
- 기존 Runtime 모듈당 receipt1024 제한, 단일 서버 main-thread writer, 기존 WorldStore staging/backup/fsync 한계 유지. 대규모 운영/동시 프로세스 writer는 별도 과제.
- 제품용 서버 완료증명 발급자는 미구현·기본 거절. 인터페이스만 연결했으며 Steam 인증/서명된 증명/실제 허브는 후속. 로컬 파일의 완료는 서버 권한 증명이 아니다.
- 사망 후 계승, 길표식 기호 일치/과거 관계, 각 막의 실제 장면/선택/완료조건, 엔딩·계승 대상은 승인 전 보류.

## P7-G (2026-12-08)
[누적 기준점](../P7_INTEGRATION_BASELINE.md)과 변경 파일/커밋 목록 작성 완료. 콘텐츠 P1~P7 신규466/전체1572, P7 신규69. 기존 Core 개발 구간과 구분, 저장/RPC 호환성·콘텐츠 추가·승인 후 원격 백업/통합 계획 명시. 실제 push/main 병합 없음. A c1c3a32 / B b6ae481 / C 1c53045 / D 5deaa8f / E 542ded3 / F 4c48ac1 / G 이 안내 포함 커밋.
