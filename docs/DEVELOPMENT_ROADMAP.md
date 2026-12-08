> 2026-12-08 콘텐츠 제작 전환: 기반 개발을 보류하고 승인된 정본/실제 콘텐츠 자료를 기다린다. P7 코드 기준 `codex/p7-story-game-integration@c92b230`은 P1~P6 포함을 확인한 원격 백업 후보이며 push/main 병합은 미실행. [보존 기준점](CONTENT_PRODUCTION_BASELINE.md) · [콘텐츠별 입력/연결 명세](CONTENT_PRODUCTION_HANDOFF.md) · [갱신된 작성 가이드](CONTENT_AUTHORING_GUIDE.md). 이번 작업은 문서만 변경, 기존1572 PASS/사람 QA NOT_RUN 유지.

> 2026-12-08 P7: 실제 v23 저장·검증된 상호작용·본인 snapshot·N수첩·제품/개발용 접속 경계 통합. 기준1503+신규69=1572 PASS, 실제 P7/P5/제1장 ENet PASS. Core0, main 및 world_store 최소 연결. 제작용 승인 메인 장면0, 완료증명 발급자 미구현·제품용 기본 거절. 사람 QA NOT_RUN. 브랜치 `codex/p7-story-game-integration`. [구현·검증](handoffs/p7-story-game-integration.md) · [누적 기준점/백업 계획](P7_INTEGRATION_BASELINE.md) · [수동 QA](MANUAL_QA_P7.md). push/main 병합 없음.

> 2026-12-07 P6: 콘텐츠 계층 진행 구조·차단된 7장 골격·로컬 완료 계약 구현. 기존1423+신규80=1503 PASS, P6 합성/기존 P5 실제 ENet PASS. Core/main/v23 변경0. 실제 게임 자동저장·허브·길표식 활성화는 미연결, 사람 QA NOT_RUN. [범위/제약](handoffs/p6-story-progression.md), [등록 가이드](STORY_CONTENT_AUTHORING.md). 브랜치 `codex/p6-story-progression`, push/main 병합 없음.

> 2026-12-04 P5-A~G: 공통 원장·선택적 v23 저장·승인 에피소드 상태·기존 대사 draft 연결·전체1423/실제ENet·화면/수동QA 준비 완료. 사람 P5 QA는 NOT_RUN. 다음은 사용자 QA 발견 문제만 수정, 최종 실내 표현/아트 교체와 미확정 서사 결정은 별도 범위. [결과](handoffs/p5-record-episode.md) · [임시 목록](PLACEHOLDER_MANIFEST.md).

> 2026-12-04 최신 순서: P4-G 사람 QA 결과 수집 → 보고된 결함만 안정화 → P4-H 승인 후 통합 → P5 합성 기록 계약/지속성 설계 검증 → 승인된 작은 에피소드 연결. 이번에는 [P4 검토](handoffs/p4-review-p5-plan.md) 및 [P5 계획](design/P5_EPISODE_PLAN.md) 문서만 작성. P5 구현 미착수, 사람 QA NOT_RUN, 원격 push/main 병합 보류. 아래 PHASE 및 과거 P단계 명칭과 구분한다.

# VESTIGE Development Roadmap
2026-11-28 최신 사용자 ACT I 지시 기준. 아래 PHASE는 과거 Chapter1/Core P 단계와 별개다. 싱글 서사 우선이며 기존 ENet은 보존한다.

| 단계 | 상태 | 선행 조건 / 완료 기준 |
|---|---|---|
| PHASE 0 현황·정본·아트 분석 | TESTED(저장소 감사), 외부 정본/에셋 확인 BLOCKED | 현재/후보 브랜치 분리, 구현·정본 대응, 검사 증거. 외부 파일 미확인은 남는다 |
| PHASE 1 Core 경계 안정화 | IN_PROGRESS | 기존 어댑터/저장 실험 유지, 이번 정적 경계 도구 TESTED. 실제 등록형 콘텐츠와 저장 복구 계약 필요 |
| PHASE 2 ACT I 콘텐츠 통합 | BLOCKED | 이렌/돌아온 길 정본 연결·생애·ID·해금 순서 확인 후 작은 이관 |
| PHASE 3 플레이/표현 통합 | NOT_STARTED | 이동·상호작용 동작 확인, 승인된 세라 소스 확보 후 별도 아트 반입 |
| PHASE 4 ACT I 수직 슬라이스 검증 | NOT_STARTED | 시작→조사→세라 절차/비교→제한적 결론→저장 재개가 연결되어야 함 |
| PHASE 5 후속 확장 | NOT_STARTED | 싱글 슬라이스 승인 이후 멀티 확장/일반 NPC 기억·장기 콘텐츠 |

## 다음 작업의 순서와 검증
1. MAIN_STORY_CANON v2.8/Narrative Draft v3.0 원문과 아트 패키지 경로 확인. 이렌 사건과 길표식의 인물·시간·해금 관계를 대응표로 확정한다. 이 단계 전 새 진실/대사/ID를 만들지 않는다.
2. 확정된 부분만 별도 통합 브랜치에서 이관. 기존 상태 validator/StoryDirector를 재사용하고 main/pixel_world/world_store 충돌을 함수 단위로 검토한다. 원본 브랜치/저장 복사본을 보존하고 작은 커밋을 되돌릴 수 있게 한다.
3. 길표식 한 경로→세라 조건부 대화→개인 기록/수첩을 연결한다. 미보유/거리/죽음/중복/다른 생애/저장 실패·재접속과 기존 이렌 조사를 회귀 검사한다. 현재 미확정 연결은 보류한다.
4. 탁본 원본/사본/허가/입회·독립 스케치·AW 비교를 정본 ID에 매핑한다. 연속 형태 대응을 동일 물체나 책임으로 확대하지 않는 음성 검사를 둔다.
5. 승인된 ACT I 종결 조건과 재개 지점을 연결한다. 이 구간까지가 최소 수직 슬라이스이며 전체5막·멀티 확장·새 AI는 선행 조건이 아니다.
6. 승인된 세라 파일이 있으면 manifest·방향/프레임·발 기준점·축척·투명도·필터·라이선스를 확인하고 실제 화면 QA한다. 스토리 규칙은 아트 경로에 의존하지 않게 한다.
7. 사람의 실제 플레이와 Godot 회귀/분리된 저장 fixture를 함께 확인한다. 릴리스 빌드/Steam 배포는 이번 범위 밖이다.

주요 위험: 병렬 story 소유권, 생애 변경 시 진행 보존, 입력/N 수첩 충돌, 부분 저장, 절차 추정의 사실화. 자동 검사 통과만으로 정본 적합성이나 실제 조작감을 승인하지 않는다.
[현재 상태](ACT1_IMPLEMENTATION_STATUS.md) · [정본/충돌](ACT1_STORY_MAPPING.md) · [검사](TEST_REPORT.md)

## 이전 Core 단계 이력 (당시 상태, 위 최신 계획 우선)
# VESTIGE Core-First Development Roadmap
2026-11-23 사용자 최신 지시가 이전 콘텐츠 중심 로드맵/6단계 순서를 대체한다. 과거 기능 이력은 docs/handoffs와 docs/PROJECT_STATUS.md에 유지한다. 과거 Chapter1 P1-A~J와 아래 Core P0~P6는 서로 다른 단계명이다.

| 단계 | 현재 상태 | 선행 조건 / 완료 기준 |
|---|---|---|
| P0 구조 분석·설계 | 검증 완료(분석·계약·이관 문서 범위) | AGENTS/ARCHITECTURE/CONTRACTS/MIGRATION/DEPENDENCY/ROADMAP, 실제 기준선과 한계 |
| P1 Core 안정화 | 진행 중(최소 독립 계약만 이번 구현) | 상태→Signal 이벤트→수명→저장/버전→권한 순서. 이번은 독립 모듈 실험, 실제 월드 어댑터 미착수 |
| P2 Core Gameplay Loop | 미착수 | 실제 접속·이동·상호작용·저장·재접속·좌표 충돌 검사 |
| P3 공통 기능 모듈 | 미착수 | NPC 지식/기억/관계/대화→생활→조사→퀘스트→역사/Journal→Gameplay |
| P4 기존 콘텐츠 이식 | 보류(정본 범위 확인 필요) | 기존 코드 재사용. DEC-02AW 원문 확인, 새 진실 추가 금지 |
| P5 싱글·멀티 지속성 | 미착수 | 동일 규칙, 권한·공개 snapshot·재접속·모듈 off·서버 재시작 |
| P6 신규 기능/그래픽 | 미착수 | 앞 단계 안정성·실제 독립 확장 증명 후 사용자 지정 콘텐츠 |

## 바로 진행하는 P1-A
기존 게임에서 호출하지 않는 작은 ModuleRuntime과 GameModule을 추가하고 테스트용 observation module을 주입한다. 등록·의존·활성/비활성·정리, 복사 상태, idempotent event, Signal 완료 통지, 독립 JSON envelope 복원, client 변이 거절을 검증한다.
별도 Manager/Autoload/ECS를 도입하지 않는다. 이 실험은 “실제 게임에 신규 콘텐츠 등록 후 싱글·멀티 재접속까지 성공”이라는 필수 확장 검증을 대체하지 않는다.

## 테스트 하네스 안정화 — 검증 완료
고정 임시 파일 경로를 실행/프로세스별로 격리했다. [결과와 다음 어댑터 계약](handoffs/core-test-isolation.md)을 참고한다. P1-B 제1장 증거 한 경로의 실제 연결·자동 검증을 완료했다. [어댑터 결과](handoffs/core-interaction-adapter.md) 참조. 공통 Interaction 전체 및 P1-C 저장 실패 처리는 미완료다.

## 다음 P1-B/P2
1. 이번 계약을 기준으로 기존 world 서비스의 읽기 투영/명령 어댑터 하나 설계.
2. 모듈 snapshot 배치와 v23 호환 정책, 허용되지 않은 콘텐츠 비공개 투영 설계.
3. 테스트 오브젝트 상호작용을 실제 게임 구성 지점에서 등록. 기존 기능/Core 수정 없이 추가 가능한지 파일 diff 기록.
4. 모듈 활성/비활성, 저장/재접속, 실제 ENet 두 클라이언트와 부정 권한 요청까지 검사.
5. 첫 생성(9,9)/문·모서리·이렌 집/예배당/시설 E·NPC T/N·ESC를 실제 조작 확인. 건물 지붕 그래픽과 발판 충돌을 혼동하지 않기.

실행 결과는 docs/handoffs/core-modular-p0-p1.md에 기록한다. 검증 완료는 해당 테스트 범위에 한정하며 전체 P1~P5 완료로 확대하지 않는다. 원격 push/PR·main 병합·API 과금·이미지 생성 없음.

## P1-C 진행 상태
저장 실패 기준선·27개 실패 주입/재시도 검사 검증 완료. [저장 완료 계약](handoffs/core-save-failure-contract.md)은 명세 확정이며 pending 상태·실패 안내·재시도 서비스 구현은 다음 작업이다. b545155까지 사용자 승인으로 원격 푸시 완료(이전의 푸시 없음 기록은 해당 작업 시점 기준).

## P1-C 최소 구현 — 자동 검증 완료 (2026-11-24)
경로별 저장 실패 상태·싱글 경고/재시도·서버 기존 자동 저장 및 메시지 연결 완료. [보고서](handoffs/core-save-status.md) 참조. 전체1072 검사, 정상 ENet 통과. 실제 멀티 실패 안내 주입과 UI 시각 검증, 모듈 저장·재시작은 후속이다.

## 병합·후속 QA (2026-11-24)
사용자 승인으로 main@0647798 병합/푸시 완료. 실제 멀티 저장 실패·복구/후발 접속 안내 및 실제 렌더 확인 완료. 동시 disconnect에서 ENet 송신 오류1회 관찰되어 최우선 후속 재현/안정화 과제로 등록. [상세](handoffs/save-status-network-qa.md).

## ENet 종료 안정화 — 재현 범위 검증 완료 (2026-11-24)
동시 종료 오류를 수정 전 재현했고, 사용하지 않는 서버 중계 비활성화·실제 연결 상태 검사로 보강했다. 수정 후 동시/미저장/순차 종료와 재접속4개 시나리오 통과. [상세 및 한계](handoffs/enet-disconnect-fix.md). 다음은 모듈 저장·서버 재시작 지속성 계약이다.

## 독립 모듈 지속성 — 검증 완료 (2026-11-28 마무리)
ModuleStore와 Runtime 검증 계약, 모듈 전용 ENet 서버 종료·재시작을 검증했다(전체1086 검사). 실제 게임 world+modules 통합은 미구현. [결과와 다음 단계](handoffs/core-module-persistence.md), [이관 경계](CORE_PERSISTENCE_PLAN.md) 참조.

## 통합 envelope 복사 이관 — 검증 완료 (2026-11-28)
기존 v23 원본/백업을 보존하며 새로운 디렉터리로 world+modules를 묶는 실험과20개 검사를 추가했다. 전체1106 검사 통과. [상세](handoffs/world-module-bundle.md). 다음은 통합 파일의 backup/복구 계약이며 production 연결은 아직 미착수다.

## PHASE 1 후속 — 2026-12-03
Core 정적 경계 검사를 전체 verify_rules 실행의 선행 조건으로 연결하고 하위 폴더 검사 누락을 보강했다. [변경과 검증](handoffs/core-boundary-regression-gate.md). ACT I 콘텐츠 이관과 실제 등록형 확장은 여전히 별도 작업이다.

## 콘텐츠 등록 후속 (2026-12-03)
2차 복원 ad3eea6 기준으로 승인 메타데이터·의존성·참조 검증을 Core 밖에 구현했다. 실제 스토리 이관은 미착수. 다음은 신뢰된 adapter 바인딩과 owner/life/public projection의 실행 계약이다. [구현 범위](handoffs/content-registration-foundation.md). 최신 요청에 따라 AD~AW/MS 상세/22장면/미확정 결말은 계속 보류한다.

## P2 E01 연결 — TESTED (2026-12-03)
E01 한 경로와 합성 콘텐츠가 같은 InteractionContent/ContentBinding 계약으로 기존 Runtime에 연결됐다. Core 변경 없음. 신규44/전체1192 및 실제 E01 ENet PASS. 제1장 전체 이관은 미완료. 다음은 RPC 요청 생애 계약, 공통 타깃 등록을 통한 composition 분기 축소 검토다. [변경·한계](handoffs/p2-content-adapter.md).

## P3 — TESTED (2026-12-03)
P3-A 요청 생애 검증, P3-B 공통 대상 등록, P3-C E01/E05 등록을 단계별 구현·검증했다. 신규50/전체1242 PASS, 실제 ENet 생애 변경/재접속 PASS. Core 수정 없음. 다음은 남은 기존 조사 대상의 작은 이관 및 비활성 대상 UX 검토다. [현재 계약](handoffs/p3-life-target-registration.md). 자동 검사 통과를 사람의 플레이 검증으로 표시하지 않는다.

## P4 완료 범위 — 2026-12-04
기존 물리5종/E08 대화/세 추론을 공통 콘텐츠 계약으로 연결했다. 신규78/전체1320 및 실제 ENet PASS. 콘텐츠 가이드와 격리 QA 실행기 준비 완료. 수동 플레이 NOT_RUN. 다음 우선순위는 MANUAL_QA_CHAPTER1 절차 실행 및 발견된 UX 문제 처리다. 신규 스토리/결말은 별도 승인 전 계속 보류한다.
