# P4-G/H 안정화·통합 검토 — 2026-12-04

상태: P4-G 실행 준비 완료 / 사람 QA 결과 대기, P4-H 로컬 분석 완료. P5 설계 초안 작성 완료, 구현 미착수.
작업 브랜치 codex/p4-review-p5-design, 기준 codex/p4-chapter1-content@60136a0. 원격 push/main 병합/게임 코드 수정 없음.

## P4-G 실행 준비와 사람 QA
[전체 체크리스트](../MANUAL_QA_CHAPTER1.md)의 실행기·main._ready/start_single 경로를 확인했다. 실행기는 허용된 QA 인자만 받고 start_single 전에 save_path를 QA 폴더로 지정한다. 사용자 저장을 복사하지 않는다. 준비된 빈 디렉터리는 `/tmp/vestige-manual-p4g-2p9suueu`이며 home/data/config/cache도 분리했다. 임시 디렉터리가 사라졌다면 아래 블록을 새로 실행한다. 원래 HOME 변수 자체를 재정의하지 않고 자식 프로세스 환경만 격리한다.

```sh
cd /Users/junheejang/Documents/Vestige/worktrees/core-modular-architecture
qa_dir=$(mktemp -d /tmp/vestige-manual-p4g-XXXXXX)
mkdir -p "$qa_dir/home" "$qa_dir/data" "$qa_dir/config" "$qa_dir/cache"
echo "QA 저장 경로: $qa_dir"
env HOME="$qa_dir/home" XDG_DATA_HOME="$qa_dir/data" XDG_CONFIG_HOME="$qa_dir/config" XDG_CACHE_HOME="$qa_dir/cache" \
  /Users/junheejang/Documents/Vestige/.tools/godot/Godot.app/Contents/MacOS/Godot \
  --path desktop --script res://tests/manual_chapter1_qa.gd \
  --log-file "$qa_dir/session.log" -- --qa-dir="$qa_dir"
```
재개는 마지막 env 명령만 같은 qa_dir로 다시 실행한다. 새 터미널에서는 기록한 경로를 qa_dir에 지정한다. 게임을 종료한 뒤 같은 명령 끝에 `--disable=chapter1.dialogue`를 붙여 비활성 대화를 비교하고, 옵션 없이 다시 실행해 복구를 확인한다. 물리 대상은 `--disable=chapter1.token`, 추론은 `--disable=chapter1.inferences`. 동시에 같은 QA 폴더를 쓰는 프로세스를 실행하지 않는다. 서버/데모 플래그는 사용하지 않는다.

| 사람의 확인: 모두 NOT_RUN | 자동 확인: 기존 P4 증거 |
|---|---|
| WASD 이동·충돌·카메라·모달 종료 | 접근 거리/지역/선행 조건/입력 경로 |
| E 물리5종, 늑대 전후 안내의 이해 가능성 | 등록/비활성/우선순위/중복 방지 |
| T 카엘 진술·세라 검토, 비활성 반응 | 세션·생애·증거 권한·이전 생애 거절 |
| N 출처·시각·사실/추정 표시·보드 사용성 | E08 및 I03/I04/I07·개인 격리 |
| 종료/재실행 후 기록과 화면 비교 | v23 fixture 저장·ENet 재접속 |
| 채집·전투·제작 조작 충돌 | 기존 분야별 회귀 |

사용자 결과 양식: 커밋/OS/Godot 버전, QA 경로, 항목, 재현 순서, 기대/실제 결과, 로그 또는 화면, PASS/FAIL/BLOCKED. 사람 QA 결과를 받기 전 기능 수정·수동 PASS 선언 없음.
비활성 대화 검토: 현재 open/choose는 거절 시 {}를 반환하고 main은 빈 응답을 표시하지 않는다. 클릭이 무시된 것처럼 보일 가능성은 코드상 확인했다. 일반적인 한 줄 안내와 오래된 대화창 정리 후보만 기록한다. 실제 QA에서 혼란/잔류 창이 보고되면 해당 경로만 수정하고, NPC/미공개 선택지/내부 ID를 누설하지 않는 회귀 검사를 추가한다. 지금은 코드 변경하지 않는다.

## P4-H 커밋 범위와 차이
이번 P1은 과거 Core P1 전체가 아니라 콘텐츠 등록 기반을 뜻한다. 기준 efe8a72(1106) → 1264400(1148,+42) → 6835a7e/2f3a2a6(1192,+44) → cef2fc0/4387222/4f57299(1242,+50) → cf9b1ef/f37a37b/62c0d7c/8a64893(1320,+78) → 58367c6/60136a0(문서·QA 준비). 합계214=42+44+50+78. 문서/실행기 smoke3건은 합산하지 않는다.

| 비교 기준 → 60136a0 | 범위와 해석 |
|---|---|
| local main 8b1f152 | 138커밋 뒤, 526파일 +25523/-314. 오래된 기준이라 이전 게임/Core 개발도 포함 |
| cached origin/main 0647798 | 18커밋 뒤, 133파일 +5449/-60. 이전 ENet 종료/독립 지속성/복사 이관 포함 |
| 콘텐츠 등록 직전 efe8a72 | 12커밋 뒤, 74파일 +3040/-34. Core 변경0 |

원격은 이번 fetch하지 않은 로컬 추적 ref다. GitHub의 현재 HEAD라고 단정하지 않는다. 전체 경로·커밋·보호 작업트리 상태는 [감사 자료](../architecture/validation/p4-review/git-audit.json)에 기록했다.
P1~P4 변경은 content 계층, main 라우팅, story 어댑터/조립, 테스트/ENet runner, 문서·로그에 한정된다. 삭제 파일 없음. 원본 조사/대화/추론 규칙과 world/world_store 변경 없음. .venv-asset/사용자 저장/빌드 파일이 이 범위에 들어가지 않았다. 변경 목록 검토에서 범위 밖 파일은 발견하지 못했지만 새로운 전수 코드 보안 심사를 의미하지 않는다.
Core 변경 없음은 P1~P4 기준에 한한다. origin/main 대비 ModuleRuntime의 검증/복원 분리와 ModuleStore 추가는 이전 b4b4c59 지속성 단계다. 이번 정적 Core 경계 검사를 재실행해 PASS(4 scripts)를 확인했다. 동적 주입·공유 Dictionary 안전성까지 증명하지 않는다.

## 저장·RPC·문서 일치
P4 production은 world.people[actor].story/v23, Runtime snapshot에 중복 복사하지 않는다. 기존 fixture 저장 및 ENet 통과 로그와 TEST_REPORT의1320/78이 일치한다. 이번은 문서만 변경하여 Godot 전체/ENet를 재실행하지 않았다. 이전 PASS를 새 실행 결과라고 표시하지 않는다.
command 조사, 대화 open/choose, reconstruct는 요청 life를 인증된 peer→actor 현재 life와 대조한다. 빈/다른 life 거절. RPC 인자 변경이 있으므로 새 서버와 클라이언트를 함께 배포해야 하며 구버전 혼용 호환을 보장하지 않는다. Steam 인증/일반 명령 전체 생애 검사는 별도다.
ARCHITECTURE의 오래된 현황표에는 등록형 콘텐츠 미착수 등 당시 설명이 남아 있다. 최신 P4 계약/TEST_REPORT가 그 부분을 대체한다. 원문을 삭제하지 않고 이번 최신 안내를 추가한다.

## 다른 작업과의 충돌
- 길표식 9235e4a와 공통 조상0647798: 양쪽 변경이 겹치는 tracked 파일은 desktop/main.gd. 입력·모달·대화·저장/RPC 라우팅을 함수 단위로 비교해야 한다. 텍스트 병합 가능과 게임 의미상 호환은 다르다. 메인 ACT I/제1장 결합은 승인 범위 밖.
- village-requests 4ba2c21는 현재 조상이다. 중복 cherry-pick 금지.
- chapter1-integration 3c242dd는 커밋 기준 문서2개가 겹치고, 실제 작업트리에 main/world/world_store/조사/테스트 등 다수 미커밋·미추적 작업이 있다. 단순 브랜치 비교에는 이 변경이 포함되지 않는다. 자동 stash/복원/clean/병합 금지. 기존 v24 실험 가능성은 별도 검토 대상이며 이번에 반입하지 않았다.
- 루트 .venv-asset 및 기존 stash를 보존했다. 실제 merge 시뮬레이션은 수행하지 않아 충돌 없는 병합을 보장하지 않는다.

## 승인 후에만 수행할 통합 계획
1. 사람 QA 결과 수집→보고된 결함만 작은 fix 커밋→관련/전체/ENet 재검증. 정상 항목도 수행자와 증거 기록.
2. 승인 후 fetch로 원격 main/작업 브랜치 최신 SHA 확인, 현재 모든 작업트리 상태와 커밋 재점검. 상태가 달라지면 diff 다시 산출.
3. 원본 브랜치 유지, 별도 integration 브랜치/작업트리에서 최신 origin/main을 기준으로 P4를 통합 검토. ancestor라면 보존된 이력을 그대로 연결하고 이미 들어간 커밋을 cherry-pick하지 않는다. 분기됐다면 merge-base 기반 검토. 길표식은 별도 승인까지 제외.
4. 충돌은 main의 요청life·세션·우선순위·입력/화면 규칙을 보존하며 수동 해결. 저장 변경은 별도 승인 계약 없으면 반입하지 않는다. .venv-asset/빌드/사용자 저장 제외.
5. Core 경계, 전체 Godot(기준1320), 실제 ENet 두 클라이언트 및 생애/재접속, 격리 수동QA 수행. 테스트 수가 같아도 누락/삭제 검토.
6. 최종 diff/커밋/결과를 제시한 후 사용자가 승인한 원격 브랜치만 push. main 병합은 별도 승인과 저장·프로토콜 호환 확인 후 진행. 이번에는 push/PR/merge 실행하지 않는다.
7. 복구는 원본 브랜치/60136a0 유지 및 통합 커밋 revert로 수행. 공개 이력 reset/force-push 금지. 저장 형식이 그대로라도 실제 사용자 저장을 테스트나 롤백 대상으로 삼지 않는다.

## 후속 설계
[P5 공통 기록 계약](../design/P5_RECORD_PRESERVATION.md) · [P5 에피소드 연결](../design/P5_EPISODE_PLAN.md). 모두 설계 제안이며 코드 구현·스토리 정본 추가 승인과 구분한다.
