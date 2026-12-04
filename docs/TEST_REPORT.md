# P5 최종 검증 — 2026-12-04
기준31424c0 전체1332(이전1320+표시12). **전체1423 PASS / FAILURES []**, 신규91=공통기록32+세계저장11+에피소드28+실제UI경로19+기존표시 새대상1. [전체 로그](architecture/validation/p5/final-rules.txt). 신규 [실제ENet](architecture/validation/p5/enet-report.json): 두클라이언트 비공개·동시중복이관·서버재시작/재접속·새생애 PASS. [기존 제1장ENet](architecture/validation/p5/legacy-enet.json)도 최종 코드에서 PASS. 대사22발췌 원문일치 별도 검사, 실제화면4장 확인. 모두 사람의 수동QA와 별개이며 P5 사람QA NOT_RUN. 초기 실패는 JSON숫자 비교/backup갱신/기존 NPC 방문이벤트 테스트 가정 수정 후 재검증했고, 상태모델/일지를 삭제하지 않았다. [상세](handoffs/p5-record-episode.md).

# P4-G 표시 회귀 — 2026-12-04
전체1332 PASS(기존1320+신규12), FAILURES []. [로그](architecture/validation/p4g-visible/rules.txt). 기존 navigation43/입력/N/저장 검사 유지. 실제 Godot 화면5장 촬영·확인, 사람 수동 재검증 대기. ENet는 이번 미실행. [상세](handoffs/p4g-visible-story-landmarks.md).

# P4 검증 결과 — 2026-12-04 마무리
기준 P3 4f57299 /1242 PASS. 브랜치 codex/p4-chapter1-content.

| 단계 | 신규 규칙 검사 | 전체 규칙 검사 |
|---|---:|---:|
| P4-A 물리3종 | 33 | 1275 PASS |
| P4-B 실패 안내 | 9 | 1284 PASS |
| P4-C 대화 | 16 | 1300 PASS |
| P4-D 추론 | 20 | 1320 PASS |

신규78개. 전체 FAILURES []. [최종 로그](architecture/validation/p4/d-rules.txt). 기존1242에 P2/P3 검사도 포함되므로 중복 합산하지 않는다.
실제 ENet 두 클라이언트: E08 인증/이전 생애 거절/세 추론/중복/타인 비공개/재접속 PASS. [결과](architecture/validation/p4/enet.json). 실제 서버 사망·후임 생애·E01/E05 재접속 회귀 PASS. [결과](architecture/validation/p4/life-enet.json).
P4-F 수동 실행기 헤드리스 smoke3건은 별도: fresh0/READY, disabled0/READY, invalid1/NO_READY. [로그](architecture/validation/p4/manual-launcher-fresh.txt). sandbox CA 경고와 스크립트 오류를 구분했으며 스크립트 오류 없음. QA 실행기는 게임 production 경로에 연결되지 않아 규칙 회귀를 다시 실행하지 않았다.
사람의 수동 플레이/화면 QA: **NOT_RUN**. 릴리스 빌드 미실행. [수동 절차](MANUAL_QA_CHAPTER1.md) · [변경 및 한계](handoffs/p4-chapter1-content.md).

아래는 이전 이력이다.

# P3 검증 — 2026-12-03
브랜치 codex/p3-life-target-registration, 기준 P2 2f3a2a6 /1192 PASS.

| 단계 | 신규 규칙 검사 | 전체 규칙 결과 | 별도 ENet |
|---|---:|---:|---|
| P3-A 생애 요청 | 11 | 1203 PASS | 위조/이전 생애/새 생애/재접속 PASS |
| P3-B 대상 등록 | 23 | 1226 PASS | 최종 단계에서 재검증 |
| P3-C E05 | 16 | 1242 PASS | E01/E05·생애 전환·재접속 및 기존 두 클라이언트 PASS |

최종 신규50개, FAILURES []. ENet 결과는 규칙 검사1242에 합산하지 않는다. Core 정적 경계4파일/2참조 PASS. Godot4.5.1. 합성 fixture/임시 저장만 사용. [최종 규칙 로그](architecture/validation/p3-c/rules.txt) · [생애 ENet](architecture/validation/p3-c/life-enet.json) · [기존 ENet](architecture/validation/p3-c/existing-enet.json) · [계약/실패 원인 및 한계](handoffs/p3-life-target-registration.md).
헤드리스 UI 입력 경로는 검사했으나 사람의 화면 QA/실제 플레이/릴리스 빌드는 미실행이다. 초기 fixture 타이밍/시설 좌표 실패는 보고서에 기록했다.

아래는 이전 이력이다.

# P2 콘텐츠 어댑터 — 2026-12-03
브랜치 codex/p2-content-adapter, 구현6835a7e. 기준1264400의1148 PASS + 신규 test_content_adapter44 PASS = **1192 PASS, FAILURES []**. Registry42개는 기준1148에 포함되며 신규 수에 재합산하지 않는다.
[전체 결과](architecture/validation/p2-content-adapter/rules.txt) · [신규44개](architecture/validation/p2-content-adapter/focused.txt) · [ENet 결과](architecture/validation/p2-content-adapter/enet.json) · [E01 서버 경로](architecture/validation/p2-content-adapter/enet-e01.txt).
ENet 신규 E01 수집/재요청 검사는 별도 프로세스 검사이며1192에 합산하지 않는다. 기존 재구성·세션 위조 차단·비공개 정보·재접속도 PASS. 최초 E01 ENet 실패는 fixture 위치를 고정으로 가정한 테스트 오류였으며 실제 movement 요청으로 수정했다. 상세 [P2 인수인계](handoffs/p2-content-adapter.md).
Core 경계4파일/2참조 PASS. Godot4.5.1. 실제 사용자 저장 사용 없음. E/N은 헤드리스 UI 경로, 사람의 실제 플레이/이미지 QA/빌드는 미실행이다.

아래는 이전 검사 기록이다.

# 콘텐츠 등록 검증 — 2026-12-03
브랜치 codex/content-registration-foundation. Godot4.5.1 전체 **1148 PASS / FAILURES []**, 이 중 신규 합성 콘텐츠 검사42개. Core 정적 경계4파일/2참조 통과. [전체 로그](architecture/validation/content-registration/rules.txt) · [신규 검사 원문](architecture/validation/content-registration/content-registry.txt).
첫 sandbox 직접 실행에서는 macOS CA 조회 경고가 있었으며 후속 전체 회귀는 권한 허용 환경에서 실행했다. 실제 사용자 저장은 사용하지 않았다. GUI/ENet/실제 콘텐츠·생애 라우팅/빌드는 이번 미실행. 범위와 해석은 [인수인계](handoffs/content-registration-foundation.md) 참조.

아래는 이전 검사 이력이다.

# 최신 검사 — 2026-12-03
브랜치 codex/core-boundary-regression-gate. Core 경계 선행 검사 통과(4파일/2참조), Python 단위 검사8개 통과, 실제 Godot4.5.1 전체 회귀1106 PASS / FAILURES []. [실행 로그](architecture/validation/core-boundary-gate/rules.txt). 합성 fixture만 사용. GUI/ENet 재검증·빌드·아트 반입은 미실행. 이번 수정은 Python 검사 도구 및 문서이며 GDScript/저장/RPC 변경 없음.

아래는 이전 감사 당시 기록이다. 현재 경계 검사는 Core 하위 폴더까지 재귀 탐색한다.

# ACT I Baseline Test Report
2026-11-28 · codex/act1-integration-baseline (게임 코드 기준39fc3e5). Godot4.5.1. 실제 사용자 저장을 테스트에 사용하지 않았다.

| 대상 | 실행/결과 | 증거 |
|---|---|---|
| 현재 Godot 규칙·회귀 | verify_rules.py, 1106 PASS, failures=[] | architecture/validation/act1-baseline/current-rules.txt |
| 별도 길표식9235e4a 격리 archive | verify_rules.py, 기존1072 PASS, failures=[] + 신규 스토리4 suite PASS | waymarker-rules.txt 및 test_main_story_*.txt |
| Core 정적 의존 경계 | Core4 파일, 리터럴 참조2개, 오류0 | core-boundaries.json |
| 경계 검사기 단위 검사 | 5 tests OK | boundary-tests.txt |

길표식 신규4 suite는 성공 문구가 `: PASS`이고 runner는 `PASS:`만 세므로 요약의 passed=0은 미실행이 아니다. contract/director/act1_foundation/waymarker 각각 종료0과 원본 PASS를 확인했다. 정확한 assertion 수는 합산하지 않았다. 후보에는 현재의 후속 Core 검사가 없으므로 1106과1072의 차이를 회귀 실패로 해석하지 않는다. 격리 archive 검사로 실제 사용자 root/worktree를 바꾸지 않았다.

## 재현
현재 worktree에서:
```sh
GODOT_BIN=/Users/junheejang/Documents/Vestige/.tools/godot/Godot.app/Contents/MacOS/Godot python3 scripts/verify_rules.py
python3 scripts/verify_core_boundaries.py
python3 -m unittest discover -s scripts/tests -p 'test_core_boundaries.py'
```
후보 검사는 origin/feature/main-story-waymarker-interaction-v1@9235e4a의 archive를 임시 디렉터리에 풀고 같은 Godot runner로 실행했다. 로그의 임시 경로는 재현 시 달라진다.

## 범위와 미실행
- 이번 변경은 문서와 Python 검사 도구다. 기존 GDScript/씬/RPC/저장/런타임 자산은 변경하지 않았다.
- 정적 검사는 desktop/core 바로 아래 GDScript의 리터럴 res:// 및 상대 .gd load/preload 경로를 검사한다. GDScript parser가 아니며 동적 경로/Callable/런타임 공유 상태는 판정하지 않는다.
- 실제 GUI 조작, 신규 길표식 전체 ENet 플레이, ACT I 완주, 세라 아트 반입/렌더, 새 Mac/Windows 빌드는 이번에 실행하지 않았다. 미실행은 실패와 구분한다.
- 이전 ENet/렌더/독립 프로브 재시작 결과는 각 기존 handoff의 증거이며 이번 재실행 결과로 합산하지 않는다.
- 정본 연결 미확정과 아트 원본 부재는 콘텐츠 통합 BLOCKED 사유다. 자동 검사 성공이 해당 승인을 대신하지 않는다.
