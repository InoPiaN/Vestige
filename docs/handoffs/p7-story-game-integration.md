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
