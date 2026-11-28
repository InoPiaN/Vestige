# ACT I Implementation Status
2026-11-28 · PHASE0 완료/PHASE1 제한적 진행. 소스: references/ACT1_DIRECTIVE_2026-11-28.txt.
상태: NOT_STARTED / IN_PROGRESS / IMPLEMENTED / TESTED / BLOCKED. TESTED는 기재된 검사 범위만 의미한다.

## 기준 분리
- 현재 작업: codex/act1-integration-baseline, 시작39fc3e5. Core 저장 실험과 종료 송신 보강을 포함한다.
- 원격 main:0647798. 후속 Core 지속성·송신 보강이 모두 병합된 상태는 아니다.
- 길표식 후보: origin/feature/main-story-waymarker-interaction-v1@9235e4a. 사용자 root 체크아웃도 이 브랜치이며 .venv-asset만 untracked. 수정하지 않았다.
- 기반 후보: state-contract59544aa → director3eba79d → act1-foundation961c7f1 → waymarker9235e4a. 이번에 병합/중복 구현하지 않았다.

| 기능 | 실제 위치·범위 | 상태/근거 | 남은 일 |
|---|---|---|---|
| 이동/충돌/전투/채집/제작/성장 | world 및 기존 개별 규칙 | TESTED, 현재1106 전체 검사 포함 | 실제 플레이·밸런스/출시 QA |
| 브란/세라/카엘 대화 | chapter1_dialogue + main 세션 | TESTED, 기존 자동/이전 ENet | 정본에 따른 확장 대사 |
| 이렌 조사 물증5개+카엘 진술 | E01/E05/E06/E07/E13 및 E08 | TESTED, 개인 증거·출처·시각·수첩 | 후속 증거/절차 |
| 비교/추론 | I03/I04/I07 연결·세라 검토 | TESTED | 다른 추론은 ID/요구조건만 있어 해금 완료 아님 |
| ACT I 종결 | 플래그/결정 기본형 존재 | NOT_STARTED(현재 플레이 경로) | 승인된 종결 범위·연출·조건 |
| 탁본·허가·입회·미세 물질·AW 비교 | 현재/길표식 후보 코드에 없음 | NOT_STARTED; 상세 진행 조건 BLOCKED | 순서·ID·출처·조건 확정 |
| 일반 스토리 상태/이벤트 | 별도 후보 main_story_contract/director | TESTED(격리 규칙 검사) | 중복 상태 소유권·정본 결합 |
| 길표식 E/N/저장 | 후보 main_story_waymarker, (3,16) | IMPLEMENTED; 규칙 검사 TESTED | 실제 배치·이동·키 입력·ENet QA 및 정본 연결 |
| 길표식 후 세라 대화 | 후보 sera_response 템플릿 | IMPLEMENTED(데이터만) | 실제 T 대화 연결 NOT_STARTED |
| 독립 Core 모듈 | Runtime/Store/lifecycle/Signal | TESTED(독립 테스트/이전 프로브) | 실제 콘텐츠/월드 이관 |
| world+modules envelope | persistence 어댑터 | TESTED(복사 이관) | 백업/복구·실제 게임 연결 |
| 승인된 세라 아트 적용 | 실파일 미발견 | BLOCKED | 파일/승인 기록 확인, 별도 QA |
| BGM/컷신 | 후보·목표 설계 | NOT_STARTED | 라이선스·승인·오디오 연결 |

## 현재 실제 플레이 가능한 범위
현재 브랜치는 마을 이동·시설·전투·제작과 세 NPC의 제한적 이렌 조사 대화, 6종 증거/진술, N 수첩, 세 관계 추론까지 코드에 연결돼 있다. 이번 검사로 입증한 것은 자동 경로이며 새로 사람처럼 전체 ACT I을 플레이한 것은 아니다.
별도 길표식 후보에는 첫 표식 조사/개인 기록/N 표시 코드가 있지만 현재 브랜치에 없다. 세라 후속, 두 번째 자료 비교, 탁본 AW, 종결은 이어진 완성 경험이 아니다.

## Core 수정 없이 확장 가능한가?
독립 테스트 모듈은 Core 변경 없이 등록·상태/이벤트·저장이 가능하다. 실제 NPC/지역/퀘스트는 main의 입력/RPC/패널, world의 prepare/act, store validator 등록을 아직 수정해야 한다. 따라서 전체 게임 수준의 독립 확장성은 IN_PROGRESS다. 별도 StoryDirector도 실제 콘텐츠 등록/세이브 소유권까지 해결한 범용 플랫폼으로 간주하지 않는다.
