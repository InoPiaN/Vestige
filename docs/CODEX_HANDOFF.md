> 2026-12-11 사용자 실제 QA: 일반 콘텐츠에서 “기능은 이상없이 잘 작동하는 거 같아” 보고 수신. 확인한 기능에서 문제 미보고로 기록. 개별 체크리스트/저장 재실행/합성 전체/P5 전체/멀티 사람 QA 완료는 미확인. [상세 범위](MANUAL_QA_P7.md). 수정할 결함 없음, 코드 변경 없음. 원격 백업 승인은 별도 대기.

> 2026-12-08 콘텐츠 제작 전환: 기반 개발을 보류하고 승인된 정본/실제 콘텐츠 자료를 기다린다. P7 코드 기준 `codex/p7-story-game-integration@c92b230`은 P1~P6 포함을 확인한 원격 백업 후보이며 push/main 병합은 미실행. [보존 기준점](CONTENT_PRODUCTION_BASELINE.md) · [콘텐츠별 입력/연결 명세](CONTENT_PRODUCTION_HANDOFF.md) · [갱신된 작성 가이드](CONTENT_AUTHORING_GUIDE.md). 이번 작업은 문서만 변경, 기존1572 PASS/사람 QA NOT_RUN 유지.

> 2026-12-08 P7: 실제 v23 저장·검증된 상호작용·본인 snapshot·N수첩·제품/개발용 접속 경계 통합. 기준1503+신규69=1572 PASS, 실제 P7/P5/제1장 ENet PASS. Core0, main 및 world_store 최소 연결. 제작용 승인 메인 장면0, 완료증명 발급자 미구현·제품용 기본 거절. 사람 QA NOT_RUN. 브랜치 `codex/p7-story-game-integration`. [구현·검증](handoffs/p7-story-game-integration.md) · [누적 기준점/백업 계획](P7_INTEGRATION_BASELINE.md) · [수동 QA](MANUAL_QA_P7.md). push/main 병합 없음.

> 2026-12-07 P6: 콘텐츠 계층 진행 구조·차단된 7장 골격·로컬 완료 계약 구현. 기존1423+신규80=1503 PASS, P6 합성/기존 P5 실제 ENet PASS. Core/main/v23 변경0. 실제 게임 자동저장·허브·길표식 활성화는 미연결, 사람 QA NOT_RUN. [범위/제약](handoffs/p6-story-progression.md), [등록 가이드](STORY_CONTENT_AUTHORING.md). 브랜치 `codex/p6-story-progression`, push/main 병합 없음.

> 최신 (2026-12-04): **P5 첫 기록 보존 에피소드**. 브랜치 `codex/p5-record-preservation`, 시작31424c0. A dadb48d / B bf6d538 / C 9da1543 / D 95667c5 / E 691020d / F c05177b / G 이 안내 포함 커밋. [구현·검증·제약](handoffs/p5-record-episode.md), [임시 데이터/대사 출처](PLACEHOLDER_MANIFEST.md), [수동 QA 실행](MANUAL_QA_P5.md). 전체1423 PASS(최신1332+91), 신규/기존 실제 ENet PASS. Core0파일. 원문22개 발췌 draft 유지. P5 사람QA NOT_RUN. 선택적 v23 record_archive 안에 위치·이력·개인 진행을 함께 저장하며 실제 사용자 저장은 사용하지 않았다. 빈집 내부는 임시 패널 표현이고 최종 실내맵 아님. push/main 병합 없음.

> 최신 (2026-12-04): P4-G 사용자 보고 표시 누락 수정. 브랜치 `codex/p4g-visible-story-landmarks`. [원인·파일·화면·검증](handoffs/p4g-visible-story-landmarks.md). 기존1320+신규12=1332 PASS. 실제 Godot 화면5장 확인, 사용자 조작 재검증 대기. 이렌 집은 임시 장소/책장 표식이며 건물 충돌 추가 없음. P5 구현 보류.

> 최신 작업 (2026-12-04): **P4-G/H 검토 및 P5-A/B 설계**. 브랜치 `codex/p4-review-p5-design`, 코드 기준 `60136a0`. [QA 실행·Git 통합 검토](handoffs/p4-review-p5-plan.md), [기록 보존 설계](design/P5_RECORD_PRESERVATION.md), [에피소드 계획](design/P5_EPISODE_PLAN.md). 문서만 변경. 사람 QA NOT_RUN/결과 대기, P5 구현 미착수. 기존1320 PASS는 P4 실행 결과, 이번 Core 정적 경계 PASS. push/merge 없음. 아래는 이전 기록이다.

> 최신 작업 (2026-12-04): **P4-A~F 제1장 콘텐츠 연결·가이드·수동 QA 준비**. 브랜치 `codex/p4-chapter1-content`. A cf9b1ef / B f37a37b / C 62c0d7c / D 8a64893 / E 58367c6 / F는 이 안내 포함 커밋. [최종 보고](handoffs/p4-chapter1-content.md). 신규78/전체1320 PASS, 실제 ENet PASS. [콘텐츠 가이드](CONTENT_AUTHORING_GUIDE.md), [수동 QA](MANUAL_QA_CHAPTER1.md). 사람의 QA는 NOT_RUN, 실행기 smoke만 확인. Core/원본규칙/v23 변경 없음. 일반 명령 권한·Steam 인증·새 장 자동 연결·대화 거절 UX는 후속. 아래는 과거 기록이다.

> 최신 작업 (2026-12-03): **P3 생애 권한·공통 조사 대상·E05 등록**. 브랜치 `codex/p3-life-target-registration`. P3-A `cef2fc0`, P3-B `4387222`, P3-C는 이 안내를 포함한 커밋. [계약/결과](handoffs/p3-life-target-registration.md). 신규50/전체1242 PASS, 생애 전환 및 E01/E05 실제 ENet·기존 두 클라이언트 PASS. Core/저장 변경 없음. 조사 RPC는 요청 life가 필수이며 새 클라이언트/서버를 함께 사용한다. 아래는 과거 기록이다.

> 최신 작업 (2026-12-03): **P2 E01 콘텐츠 어댑터 연결**. 브랜치 `codex/p2-content-adapter`, 구현 `6835a7e`. [인터페이스·확장성·검증·제약](handoffs/p2-content-adapter.md). 기준1148 + 신규44 =1192 PASS. 실제 E01 ENet/기존 재접속 PASS. Core/Registry/저장 형식 변경 없음. 네트워크 요청 당시 life 전달 계약은 후속이며 직접 어댑터의 stale-life 검증과 구분한다. 아래는 과거 기록이다.

> 최신 작업 (2026-12-03): **콘텐츠 등록·의존성·참조 검증 기반**. 브랜치 `codex/content-registration-foundation`. [계약 대조·API·검증 한계](handoffs/content-registration-foundation.md). 문서 근거 origin/docs/story-canon-recovery@ad3eea6. 최신 지시에 따라 AD~AW 등 미확정 콘텐츠는 구현 보류. 실제 게임/저장/스토리 변경 없이 합성 테스트만 추가. 아래는 과거 기록이다.

> 최신 작업 (2026-12-03): **Core 경계 검사를 전체 회귀 선행 조건으로 연결**. 브랜치 `codex/core-boundary-regression-gate`. [변경/복구/한계](handoffs/core-boundary-regression-gate.md). 중첩 Core 파일 검사 및 잘못된 의존의 Godot 실행 전 차단 추가. 정본·아트 경로 확인은 여전히 필요하며 콘텐츠 병합/원격 push 없음.

> 최신 작업 (2026-11-28): **ACT I 기준점 감사와 Core 정적 경계 검사**. 브랜치 `codex/act1-integration-baseline`, 시작39fc3e5. [상태](ACT1_IMPLEMENTATION_STATUS.md) · [정본/브랜치 충돌](ACT1_STORY_MAPPING.md) · [검사](TEST_REPORT.md). 현재1106 PASS, 별도 길표식 후보1072 PASS + 신규4 suite PASS, 경계 도구5 단위 검사 PASS. gameplay 변경/병합/푸시/빌드 없음. 정본 원문·세라/PixelLab 원본 경로 확인이 필요하다. 아래는 시점별 과거 기록이다.

> 최신 작업 (2026-11-28): **월드·모듈 통합 envelope 복사 이관 실험**. 브랜치 `codex/core-module-persistence`. [이관·검증·제한](handoffs/world-module-bundle.md) 참조. 전체1106 검사 통과. v23 원본 보존, 실제 게임 저장 경로는 미연결. 로컬 커밋만 수행.

> 최신 작업 (2026-11-28): **Core 독립 모듈 저장·실제 프로브 서버 재시작 검증 마무리**. 브랜치 `codex/core-module-persistence`. [구현·검증·통합 전 제한](handoffs/core-module-persistence.md) 참조. 전체1086 검사 및 프로브 재시작 PASS. 실제 게임 v23과의 통합 저장은 미구현. 로컬 커밋만 수행.

> 최신 작업 (2026-11-24): **동시 종료 ENet 송신 오류 수정·재현 검증 완료**. 브랜치 `codex/save-status-network-qa`. [원인·최소 수정·회귀 결과](handoffs/enet-disconnect-fix.md) 참조. 동시/미저장/순차 종료4회 및 각각 재접속, 전체1072 검사·기존 ENet 통과. 로컬 커밋, main0647798 유지.

> 최신 작업 (2026-11-24): **main 병합0647798 및 저장 상태 네트워크/렌더 QA**. 후속 브랜치 `codex/save-status-network-qa`. [병합·검증·발견한 종료 경쟁 조건](handoffs/save-status-network-qa.md) 참조. 순차 종료 QA PASS, 동시 종료 ENet 송신 오류는 미해결.

> 최신 작업 (2026-11-24): **미저장 상태·저장 재시도 구현**. [결과와 한계](handoffs/core-save-status.md) 참조. 전체1072 검사 및 정상 ENet 재접속 통과. 실제 UI 배치와 멀티 실패 안내 주입 검증은 후속. 로컬 커밋, 원격 b545155 유지.

> 최신 작업 (2026-11-23): **P1-C 저장 실패 주입·계약**. 사용자 승인으로 b545155까지 원격 푸시 완료. [저장 실패 검증·후속 구현 계약](handoffs/core-save-failure-contract.md) 참조. 이번 후속 변경은 테스트/문서이며 런타임 저장 실패 UI·재시도는 아직 미구현.

> 최신 작업 (2026-11-23): **P1-B 증거 상호작용 어댑터 연결**. 브랜치 `feature/core-modular-architecture`. [변경·검증·한계](handoffs/core-interaction-adapter.md) 참조. 전체1031 검사와 ENet 재접속 통과. 저장/RPC 형식 유지, Core 이벤트 연결은 후속 단계. 로컬 커밋만 수행.

> 최신 작업 (2026-11-23): **Core 회귀 테스트 격리**. 브랜치 `feature/core-modular-architecture`. [격리 결과·다음 어댑터 계약](handoffs/core-test-isolation.md) 참고. 기존 게임 동작/저장/RPC 변경 없음. 로컬 커밋만 수행.

> 최신 작업 (2026-11-23): **Core-first P0 문서화와 독립 P1-A 계약**. 브랜치 `feature/core-modular-architecture`, 작업 트리 `worktrees/core-modular-architecture`. [최신 인수인계](handoffs/core-modular-p0-p1.md)와 [Core 로드맵](DEVELOPMENT_ROADMAP.md)을 먼저 읽으세요. 기존 게임 연결은 후속 단계이며 원격 push/PR 없음. 아래는 과거 기록입니다.

> 최신 작업 (2026-11-21): **0.5.19 마을 게시판·반복 납품 의뢰** 완료. 브랜치 `codex/village-requests`, 작업 트리 `/Users/junheejang/Documents/Vestige/worktrees/professions-and-skills`. [의뢰 인수인계](handoffs/village-requests.md)와 [전체 점검표](PROJECT_STATUS.md)를 먼저 읽으세요. 아래는 과거 기록입니다.

> 최신 작업 (2026-11-21): **0.5.18 지역 채집·약초꾼 입문** 완료. 브랜치 `codex/herbalist-foraging`, 작업 트리 `/Users/junheejang/Documents/Vestige/worktrees/professions-and-skills`. [채집 인수인계](handoffs/herbalist-foraging.md)와 [전체 점검표](PROJECT_STATUS.md)를 먼저 읽으세요. 아래는 과거 기록입니다.

> 최신 작업 (2026-11-19): **0.5.17 NPC 생활 일정·상단 하늘 그림** 완료. 브랜치 `codex/npc-daily-life`, 작업 트리 `/Users/junheejang/Documents/Vestige/worktrees/professions-and-skills`. [생활 인수인계](handoffs/npc-daily-life.md)와 [전체 점검표](PROJECT_STATUS.md)를 먼저 읽으세요. 아래는 과거 기록입니다.

> 최신 작업 (2026-11-19): **0.5.16 안개나루 여행** 완료. 브랜치 `codex/mist-harbor-travel`, 작업 트리 `/Users/junheejang/Documents/Vestige/worktrees/professions-and-skills`. [여행 인수인계](handoffs/mist-harbor-travel.md)와 [전체 점검표](PROJECT_STATUS.md)를 먼저 읽으세요. 아래는 과거 기록입니다.

> 최신 작업 (2026-11-19): **0.5.15 잿빛 숲 원정** 완료. 현재 브랜치 `codex/ashwood-expedition`, 작업 트리 `/Users/junheejang/Documents/Vestige/worktrees/professions-and-skills`. [원정 인수인계](handoffs/ashwood-expedition.md)와 [전체 점검표](PROJECT_STATUS.md)를 먼저 읽으세요. 아래는 과거 기록입니다.

> 최신 작업 (2026-11-17): **0.5.14 전사·사냥꾼 / 스승 / 단궁 / 기술** 완료. 현재 작업 트리는 `/Users/junheejang/Documents/Vestige/worktrees/professions-and-skills`, 브랜치 `codex/professions-and-skills`. 임시 경로에서 영구 경로로 이동했습니다. [최신 인수인계](handoffs/professions-and-skills.md)와 [전체 기능 점검표](PROJECT_STATUS.md)를 먼저 읽으세요. 아래 경로/버전은 과거 기록입니다.

> 추가 요청 (2026-11-13): 직업·NPC·아이템·스킬 확장을 개발 계획에 등록했다. `PROJECT_STATUS.md`와 `DEVELOPMENT_ROADMAP.md`의 신규 확장 계획 참조. 이번 변경은 문서만이며 실행본은0.5.13 유지. 세부 후보는 미확정, 구현 전 참고 조사/승인 필요.

> 최신 작업 (2026-11-13): **0.5.13 장비 거래·되사기·유료 수리**. 작업트리 `/private/tmp/vestige-gear-provenance`, 브랜치 `codex/equipment-trade-repair`. [최신 인수인계](handoffs/equipment-trade-repair.md)와 [전체 기능 점검표](PROJECT_STATUS.md)를 먼저 읽으세요.

> 최신 작업 (2026-11-12): **0.5.12 방어구 강화와 도트 효과**. 실제 작업트리 `/private/tmp/vestige-gear-provenance`, 브랜치 `codex/armor-upgrades`. [최신 인수인계](handoffs/armor-upgrades.md)를 먼저 읽으세요.

> 최신 작업 (2026-11-12): **0.5.11 복수 부재 제작 계획**. 실제 작업트리 `/private/tmp/vestige-gear-provenance`, 브랜치 `codex/offline-crafting-queue`. [최신 인수인계](handoffs/offline-crafting-queue.md)를 먼저 읽으세요. 아래는 초기 단계의 기록입니다.

# Vestige 인계 — 2026-11-05 최신

## 사용자 의도
Steam 출시용 픽셀 다크판타지 지속 세계 RPG. 싱글/멀티 완전 분리, 부재 생활, 현실 1년 이상 수명, 경지/부활, 남겨진 일기. 작은 픽셀로 개성 있는 인물. 마을 아트는 현재 수준 유지. 사용자는 작업 목록 후 순차 실행을 선호한다.

새 핵심: 집/부동산/건축, 사망 후 집·현장·묘비에 기록이 남고 새 인물로 죽음의 진실을 추적하는 플레이. 전체 개발 목록과 구체 설계는 `docs/DEVELOPMENT_ROADMAP.md`가 최신 기준이다. 주택/수사는 아직 미구현.

## 이번 완료
- `desktop/world.gd`: 외형 검증, 장비 상태, 기존 저장 보완, 장착 철검에 따른 공격력.
- `desktop/main.gd`: 신규 싱글 생성 화면, 외형 선택, 새 삶 생성, 장비 창, 투구 숨김, 멀티 외형 등록.
- `desktop/pixel_world.gd`, `portrait.gd`: 머리 3종/색 4종, 피부 3종/의복 4종, 갑옷/후드/망토/철검 레이어와 미리보기.
- 갑옷/후드/망토는 시작 외형 장비이며 방어력은 아직 없음. 철검 소유와 착용은 분리. 제작 시 자동 장착, 부재 제작은 보관.
- 규칙 9개 검사, 외형/장비/생성 UI/저장 검사 12개 통과. 두 ENet 클라이언트의 외형/장비/이동 동기화 통과. 임시 서버 종료 완료.
- 실제 Godot 렌더러로 생성/장비 UI 확인. `artifacts/art/character-creation.png`, `character-equipment.png`. `scripts/render_customization.gd`로 재생성.
- Mac `builds/Vestige-0.3.0.app`, Windows `builds/windows-0.3.0/Vestige.exe`. Mac 정규화/서명 검증 통과. Windows 실기 실행 미검증.
- 기존 사용자 저장은 직접 편집하거나 초기화하지 않음. 테스트 저장은 /tmp의 별도 파일 사용.

## 다음 작업
1. 4방향 걷기/공격/피격과 장비 애니메이션. 현재 공통 자세/발 움직임/검격 효과만 있다.
2. 저장 버전/복구 및 전투-유적-귀환 완결 검증. 장비 실제 마우스 조작의 장시간 수동 QA와 Windows 실기 검증도 필요.
3. 주택 한 채와 인물 생애 ID, 사건 ID, 집/현장/묘지 단서 보존 및 조사 수첩으로 한 사건 완결.
4. 두 번째 마을·건축/부동산 확장, NPC 관계, 성장·경지·제작·부활, Steam 순서. 상세 체크리스트는 개발 목록 참고.

## 실행/검증
Godot: `.tools/godot/Godot.app/Contents/MacOS/Godot`
프로젝트: `desktop/project.godot`
검사: `--headless --path desktop --script tests/test_world.gd --log-file /tmp/vestige-tests.log` 및 `tests/test_customization.gd`.
네트워크: 별도 `-- --server --world-file=/tmp/고유파일.json` 서버와 `tests/network_client.gd` 두 프로세스. 로컬 UDP 접근은 sandbox 밖 실행이 필요할 수 있다.
Mac 후처리: `python3 scripts/finalize_macos.py builds/Vestige-0.3.0.app`
일반 실행은 기존 single-world.json, `-- --qa`는 qa-world.json 사용. QA에서도 저장 삭제하지 않는다.

`vestige` 크레딧 회복 예약은 이전에 삭제 완료. 자동 예약 없음. 사용자 요청 없는 에이전트 위임/출시/구매 하지 않는다.

## 최신 0.3.1: 인벤토리

`desktop/items.gd` 카탈로그와 `inventory_panel.gd` 추가. 기존 자원 수량을 단일 원본으로 읽고 시작 장비 소유는 belongings에 저장. 아이콘/필터/정렬/설명/수량/착용·해제/약초 사용/I 단축키. 단일은 모달 정지, 멀티는 시간 계속. 가득 찬 체력에 약초 사용 차단. 인벤토리 테스트 9개 통과, 기존 규칙9/외형12 검사 통과. `artifacts/art/inventory.png` 렌더러 결과 확인. 최신 빌드는 `builds/Vestige-0.3.1.app`, `builds/windows-0.3.1/Vestige.exe`.

후속: 개별 장비 옵션/내구도, 드래그·묶음 분할, 무게, 보관함·유품·증거 아이템. 이번 버전은 종류별 묶음 관리. Windows 실기 미검증.
