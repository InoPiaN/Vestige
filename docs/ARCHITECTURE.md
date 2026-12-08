> 2026-12-08 콘텐츠 제작 전환: 기반 개발을 보류하고 승인된 정본/실제 콘텐츠 자료를 기다린다. P7 코드 기준 `codex/p7-story-game-integration@c92b230`은 P1~P6 포함을 확인한 원격 백업 후보이며 push/main 병합은 미실행. [보존 기준점](CONTENT_PRODUCTION_BASELINE.md) · [콘텐츠별 입력/연결 명세](CONTENT_PRODUCTION_HANDOFF.md) · [갱신된 작성 가이드](CONTENT_AUTHORING_GUIDE.md). 이번 작업은 문서만 변경, 기존1572 PASS/사람 QA NOT_RUN 유지.

> 2026-12-08 P7: 실제 v23 저장·검증된 상호작용·본인 snapshot·N수첩·제품/개발용 접속 경계 통합. 기준1503+신규69=1572 PASS, 실제 P7/P5/제1장 ENet PASS. Core0, main 및 world_store 최소 연결. 제작용 승인 메인 장면0, 완료증명 발급자 미구현·제품용 기본 거절. 사람 QA NOT_RUN. 브랜치 `codex/p7-story-game-integration`. [구현·검증](handoffs/p7-story-game-integration.md) · [누적 기준점/백업 계획](P7_INTEGRATION_BASELINE.md) · [수동 QA](MANUAL_QA_P7.md). push/main 병합 없음.

> 2026-12-07 P6: 콘텐츠 계층 진행 구조·차단된 7장 골격·로컬 완료 계약 구현. 기존1423+신규80=1503 PASS, P6 합성/기존 P5 실제 ENet PASS. Core/main/v23 변경0. 실제 게임 자동저장·허브·길표식 활성화는 미연결, 사람 QA NOT_RUN. [범위/제약](handoffs/p6-story-progression.md), [등록 가이드](STORY_CONTENT_AUTHORING.md). 브랜치 `codex/p6-story-progression`, push/main 병합 없음.

> P5 보충 (2026-12-04): [선택적 기록 원장](../desktop/features/records/record_archive.gd)이 기존 v23 파일 내부에 기록/개인 진행을 함께 저장한다. 후보 world 저장 성공 후 적용하며 기존 staging/backup 재사용. 기존 ModuleStore/WorldModuleBundle의 독립 실험을 production sidecar로 연결한 것은 아니다. Core 수정0. 콘텐츠별 기록 로직·표현은 story에, 원장 검증·트랜잭션은 features/records에 분리. [계약/검증](handoffs/p5-record-episode.md).

> 2026-12-04 현황 보충: 콘텐츠 등록 P1~P4(efe8a72→60136a0)의 Registry/Binding 및 물리·대화·추론 어댑터는 실제 제1장에 연결되어 자동 검증됐다. 아래 오래된 미착수 표기는 당시 상태다. Core 변경0은 이 범위 기준이며 cached origin/main 대비 이전 지속성 Core 변경은 존재한다. ModuleStore/WorldModuleBundle은 여전히 실험 경로다. [현재 감사와 호환성](handoffs/p4-review-p5-plan.md), [P5 설계·미구현 경계](design/P5_RECORD_PRESERVATION.md)를 참조한다.

# Core-First Architecture
2026-11-28 · 현재 기준 39fc3e5 + codex/act1-integration-baseline의 문서/검사 도구. 목표 구조와 실제 연결을 구분한다.

## 확인된 현황
- origin/main=0647798. 현재 작업은 기존 673dd1a 조사 통합 위에 저장 실패 안내, ENet 종료 보강, 독립 모듈 지속성 및 복사 이관을 누적했다.
- root는 feature/main-story-waymarker-interaction-v1@9235e4a이며 이번에 수정하지 않았다. 길표식 계열은 현재 브랜치에 미병합이다.
- 기존 chapter1-integration의 미커밋 v24, 스태시, .venv-asset은 보존한다. production 세계 저장은 v23이다.
- DEC-02AW의 형태 대응과 추론 한계는 최신 사용자 지시에서 확인했다. 그 사이 결정이나 MAIN_STORY_CANON 원문까지 확인한 것은 아니다. [대응표](ACT1_STORY_MAPPING.md) 참조.
- 최신 기능 상태는 [ACT I 현황](ACT1_IMPLEMENTATION_STATUS.md), 검증 범위는 [검사 보고](TEST_REPORT.md)를 기준으로 한다.

## 실제 폴더·진입점
desktop/project.godot → desktop/main.tscn → main.gd(Node).
main은 코드로 UI/PixelWorld를 생성하고 single/server/client를 선택한다. 프로젝트에 Autoload 항목은 없다. RefCounted 정적 규칙이 Dictionary를 인자로 받아 갱신하며 scene마다 월드 상태를 소유한다. 별도 ECS/전역 이벤트 버스도 없다.

| 경로 | 현재 역할 |
|---|---|
| main.gd | 입력/모달/실행 모드/ENet/대화 세션/조합 요청/화면/저장 호출. 게임의 주요 결합 지점 |
| world.gd | 월드/인물 생성, 이동·충돌·시간·전투, act, load/save |
| world_store.gd | 저장v23 및 구버전 검증, .tmp/.bak 교체·복구 |
| story/chapter1_bridge.gd | 게임→제1장 얇은 어댑터, 생존/직접조종/village 게이트 |
| story/chapter1_save_contract.gd | 선택적 people[id].story 구조 읽기 전용 검증 |
| story/chapter1_rules/investigation/dialogue | 증거 매핑/추론/관계, 발견 기록, NPC와 증거별 선택지 |
| professions/foraging/travel/npc_life/village_requests | 이미 분리된 성장/채집/지역/일정/반복 의뢰 규칙 |
| craft_*, house_*, village_market, armor_*, sword_upgrade | 제작·보관·시장·장비 규칙과 상태 초기화 |
| investigation/evidence_items/witness/death_belongings | 별도의 사망 사건·목격·실물 증거·유품 |
| pixel_world/portrait/*_panel.gd | 렌더링/화면. 조건 일부를 직접 규칙에서 읽음 |
| desktop/tests, scripts | 규칙/헤드리스 UI/ENet/렌더 검사. 기준선은 별도 측정 |
| game.mjs/server.mjs/public/test | 보조 웹 시제품. Godot Core의 대체 구현으로 간주하지 않음 |

main.gd에는 Chapter1의 직접 preload와 전용 RPC가 있고, world_store에는 해당 save validator의 직접 참조가 있다. bridge 상단의 “not wired yet” 주석은 현재 main 연결 상태와 맞지 않는 과거 주석이다. 이를 실제 미구현으로 오판하지 않는다.

## 목표 계층과 현재 차이
| 계층 | 목표 | 현재/이번 처리 |
|---|---|---|
| Engine | Godot Input/Node/Scene/Resource/Signal/ENet | 유지 |
| Core | 상태 소유·명령/이벤트·모듈 수명·저장/권한 계약 | 독립 Runtime/Module/Store 구현. SaveCheckpoint 및 증거 어댑터는 실제 연결, Runtime 상태는 기존 세계 루프에 미연결 |
| Feature | NPC/Interaction/Investigation/Quest/History/Gameplay 공개 서비스 | 기존 정적 모듈 재사용, P3에서 작은 어댑터로 순차 이관 |
| Content | Ash Village/Chapter1/NPC/증거/대화 데이터 | 현재 GDScript const와 규칙 혼합. P4에서 승인된 데이터만 분리 |
| Presentation | Scene/UI/스프라이트/효과 | 이번 변경 없음. 장기적으로 asset key→Resource 교체, 규칙은 Texture 경로에 의존하지 않음 |

Content→Feature→Core→Engine. 구성 지점(composition root)은 모듈을 알고 등록할 수 있지만 Core가 콘텐츠를 preload하면 안 된다. main.gd를 즉시 순수 Core로 이름만 바꾸지 않는다.

## 권한·생애·지속성
world.people는 계정/토큰별 현재 인물, life는 새 생애 ID, room은 지역이다. 공개 정의 ID와 인스턴스/생애/네트워크 peer를 구분한다. NPC ID만으로 다른 지역의 동명 좌표에 접근하지 않는다.
싱글은 로컬 권한 규칙, 멀티는 서버만 변이. 클라이언트는 의도만 제출한다. story/사망 진실/유품 비공개 정보는 snapshot 투영에서 제거한다. 48자리 토큰은 Steam 인증이 아니다.
v23 load→검증→보완→(싱글 경과 시간)→checkpoint가 기존 안전 경로다. 모듈 envelope는 이번에 이 파일에 삽입하지 않는다.

## 독립 Core 구현과 실제 연결 범위
content-free ModuleRuntime(Node), GameModule(RefCounted), ModuleStore, SaveCheckpoint가 desktop/core에 있다. Runtime은 복사된 소유 상태·등록/의존·활성/비활성·Signal·JSON snapshot을 제공한다. ModuleStore는 검증 후 staging/교체하며 손상·미래 형식의 기존 파일을 보존한다. 백업/fsync/동시 writer 지원은 아직 없다.
SaveCheckpoint는 main의 기존 저장 호출에 연결되어 실패 상태/재시도를 관리한다. Chapter1InteractionAdapter는 기존 조사 규칙의 한 경로를 연결한다. 새 Runtime으로 전체 게임 규칙을 옮긴 것은 아니다.
WorldModuleBundle은 Core 밖 구성 계층에서 v23과 모듈 envelope를 결합하고 새 경로로 복사한다. 실제 게임 자동 저장에는 미연결이다. 기존 파일을 자동 이관하지 않는다.
ENet은 서버 relay를 끄고 실제 연결/채널 상태를 확인한다. 독립 프로브의 재시작 검증과 실제 게임 전체 지속성 완료를 구분한다.
Core 정적 경계 검사: `python3 scripts/verify_core_boundaries.py`. 리터럴 경로만 검사하며 동적 주입/공유 상태는 코드 검토가 필요하다.

## 기능 현황과 미완료 경계
| 분야 | 실제 구현 | 목표 대비 상태 | 검사 근거 |
|---|---|---|---|
| 이동·충돌·전투·채집·제작·품질·강화·수리 | world 및 개별 규칙/패널 | 구현 완료(현 시제품 범위) | 기존 규칙 테스트, 이번 실제 조작은 미실행 |
| 직업·기술·생활 일정·여행·의뢰 | professions/npc_life/travel/requests | 부분 구현; 전체 콘텐츠 목표 미완료 | 분야별 기존 테스트 |
| 사망·유품·집·보관·일지 | investigation/house/storage/history | 부분 구현; 자유 건축·부활 완성 아님 | 분야별 기존 테스트 |
| 제1장 증거·대화·수첩·제한적 재구성 | story modules+main 연결 | 구현 완료(현재 제한적 조사 범위) | 제1장 자동 검사·ENet; 이야기 전체 완성 아님 |
| 싱글/서버 권한·저장 | main/world/store v23 | 부분 구현; Steam 인증/장기 운영 미완료 | 저장 회귀·실제 ENet 합성 fixture |
| 공통 Core | 독립 ModuleRuntime 실험 | 독립 계약 TESTED / 실제 이관 IN_PROGRESS | 테스트 전용 모듈, 실제 게임 미연결 |
| 데이터 등록형 콘텐츠·일반 퀘스트 그래프·NPC 기억 AI | 목표 설계 | 미착수 | 구현 증거 없음 |
| Steam 출시·최종 Mac/Windows 품질 | 기존 시제품 빌드 이력만 | 미완료 | 이번 재빌드/실사용 QA 미실행 |

각 분야의 검사 수와 제한은 최신 handoff를 기준으로 한다. 상태는 게임 전체의 완성을 의미하지 않는다.
