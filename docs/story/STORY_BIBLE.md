# VESTIGE STORY BIBLE — 우리가 남긴 길
통합 인덱스 v0.3 · 2026-12-08. 사용자 첨부 v3.1(2026-11-24)을 기준으로 12개 정본과 22개 번호 장면 및 프롤로그/에필로그를 확보했다. 장면 초고와 최종 정본을 분리한다.

## 작품 핵심
과거를 완벽하게 되찾는 이야기가 아니라, 과거에 공백이 남아 있어도 자신과 다른 사람이 확인한 사실을 책임 있게 다루며 현재의 삶을 선택하는 이야기.
주인공은 사고로 자전적 기억 일부를 잃고 잿빛 마을에서 살아온 옛 탐사자다. 옛 조사단의 이정표를 계기로 카엘·리안·아르덴과 함께 조사했던 계승의 길을 따라간다. 아르덴의 합의 없는 관측 확대가 기억 손상을 초래했다. 현재 미검증 경로가 통행 기준으로 확정되는 위험을 안전하게 격리하고 검증된 연결을 복구한다. 과거의 기억을 완벽히 복원하지 않고 새로운 흔적을 남긴다.

## 제작 문서 읽는 순서
1. [원본 출처 기록](sources/main/VESTIGE_STORY_v3.1_SOURCE.md) / [전체 텍스트](sources/main/VESTIGE_STORY_v3.1_extracted.txt)
2. [MS-01~12 정본](MAIN_STORY_CANON_v2.8.md)
3. [프롤로그·22개 장면·에필로그](NARRATIVE_DRAFT_v3.0.md) / [장면 카탈로그 JSON](scenes/SCENE_CATALOG.json)
4. [CHARACTER BIBLE](CHARACTER_BIBLE.md) / [WORLD BIBLE](WORLD_BIBLE.md)
5. [프롤로그 + ACT I 제작 명세](production/ACT_I_PRODUCTION_SPEC.md) / [아트·음악 목록](production/ACT_I_ASSET_LIST.md)
6. [출처·충돌 대응](STORY_SOURCE_RECONCILIATION.md) / [결정 이력](STORY_DECISIONS.md)

## 메인 서사 구간
| 구간 | 제목 | 장면 | 서사 목적 |
|---|---|---|---|
| 프롤로그 | 두 권의 수첩 | 번호 외 | 두 이름이 동일한 삶에 공존 |
| ACT I | 돌아온 길 | 01~03 | 과거 발자취 검증 |
| ACT II | 사라진 조사단 | 04~07 | 동료와 협업의 역사 |
| ACT III | 살아 있는 지도 | 08~11 | 길은 계속되는 검증 |
| ACT IV | 완전한 기록 | 12~16 | 사고의 책임과 현재 위험 구분 |
| ACT V | 나의 흔적 | 17~22 | 안전 격리와 복구, 현재 책임 선택 |
| 에필로그 | 다음 여행자 | 번호 외 | 동일 인물의 공동 세계 진입 |
모든 장면은 v3.1 초고이며 제품 활성화 승인과 다르다. 작가용 스포일러와 플레이어에게 공개되는 정보를 분리한다.

## 별도 지역 조사 콘텐츠
이렌 제1장 「마지막 약속」과 폭풍 에피소드: [구현 대응](CHAPTER_I_IMPLEMENTATION.md), [DEC-01/02/A~AC](CHAPTER_I_APPROVED_DECISIONS.md), [기존 대사 원문](sources/chapter1/CHAPTER1_BRAN_IRENE_STORM_SCENE_DRAFT.md). 메인 ACT I과 자동 병합하지 않는다. P5의 대사·연출 22개는 메인 번호 장면 22개와 다른 집합이다. AD~AW는 미확보.

## 현재 보류
과거 이름 문자열, 사고 이후 정확한 시간, 리안 사망 원인·시점, 메인 세라 기록 열람 규칙, 인증 UI/기술 순서, 서명 UI/저장값, 동일 인물 연속성과 사망·후계자/멀티 기술 계약, NPC 기술 ID 매핑 및 등장 시점. P7 사용자 보고 1,572 PASS, 실제 제작 장면 0 활성화 및 제품용 멀티 진입 거절. 본 문서 변경은 코드/저장/테스트 실행/활성화가 아니다.

## DEC-WORLD-001 (승인)
잿빛/잿불 마을은 하나의 시작 마을이다. 메인 ACT I과 이렌 사건은 공간을 공유하되 서로의 필수 진행 조건이 아니다. [시작 마을 설계](production/STARTING_VILLAGE_DESIGN.md)는 제작 제안이며 상세 지형과 인물 매핑은 별도 검토한다.

## DEC-WORLD-002/003 (승인)
공식 명칭 잿빛 마을(Ash Village). 세라와 카엘은 메인/지역 서사에서 각각 동일 인물. 지역 사건과 메인 사고의 인과를 결합하지 않는다. [NPC 생활 및 동선 제작 제안](production/VILLAGE_NPC_FLOW.md).

## DEC-WORLD-004 (승인)
스토리 진행에 따른 제한적 NPC 이동. 지역 조사 독립성 유지, 카엘 ACT II 보급 지점 재회 유지. [NPC 동선](production/VILLAGE_NPC_FLOW.md). [마을 아트 디렉션](production/ASH_VILLAGE_VISUAL_DIRECTION.md)은 다음 결정 후보.

## DEC-WORLD-005 (승인)
잿빛 마을의 시각 정체성: 생활의 온기가 남은 회색 마을, 더 깊은 어둠 속 꺼지기 전 등불처럼 희미한 사람의 온기. [아트 디렉션](production/ASH_VILLAGE_VISUAL_DIRECTION.md), [환경 마스터 시트 브리프](production/ASH_VILLAGE_ENV_MASTER_BRIEF.md). 시각적 비유이며 추가 사건 설정은 아니다.

## 전문 AI 제작 분업 (2026-12-09)
사용자 지시에 따라 ChatGPT는 텍스트 시안/명세/프롬프트/검수, 전문 AI는 실제 에셋 생성, Codex는 규격 및 게임 연결을 담당한다. [제작 운영 규칙](production/AI_PRODUCTION_WORKFLOW.md), [환경/지면 제작 프롬프트](production/ASH_VILLAGE_ASSET_PROMPTS.md). 별도 요청 없이 직접 이미지·음악·영상 생성하지 않는다.
