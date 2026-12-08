# 콘텐츠 제작 인계 명세
2026-12-08 · 코드 기준 codex/p7-story-game-integration@c92b230. 이번 변경은 문서만이며 실행 콘텐츠·신규 공통 시스템·아트·음악을 추가하지 않는다.

## 제작 단위와 공통 입력
한 번에 승인된 작은 장소/상호작용/장면 단위로 연결한다. 모든 항목에 아래 정보를 함께 제공한다.

| 항목 | 필요한 입력 |
|---|---|
| 식별 | 안정적인 기술 ID, 정본 ID가 있으면 별도 필드, 소유 모듈, 참조 ID |
| 근거 | 출처 문서/커밋/관련 결정 ID, 원문 위치, 승인 여부, 사용 가능한 정확한 범위 |
| 상태 | planned/specified/implemented/verified를 구분. approved/draft/provisional/placeholder는 서사 승인 상태로 별도 관리 |
| 규칙 | 시작·선행·완료 조건, 선택/실패/재시도/반복 정책, 효과와 보상(없으면 없음) |
| 소유권 | world 또는 person/life, 서버 권한, 공개 범위, 사망·새 생애·재접속 시 동작 |
| 표현 | 플레이어용 이름/목표/대사/설명, 표시 시점, 숨길 정보, 에셋 연결 키 |
| 검증 | 정상 경로와 금지 경로, 구 저장·실패·생애·중복·거리·UI 기대 결과 |

기술 ID와 정본 증거 ID는 같다고 가정하지 않는다. 표시 문구/아트 교체 때문에 저장 ID를 변경하지 않는다. 원본 대사는 승인 없이 새로 쓰거나 다듬지 않는다. 자료가 없는 항목은 비워 두고 차단한다.

## 유형별 현재 지원과 연결
아래 경로는 저장소 루트 기준이다. '기존 코드 확장'은 승인된 콘텐츠를 기존 함수에 작은 단위로 연결한다는 뜻이며 새 기반 시스템 개발의 허가는 아니다.

| 콘텐츠 | 현재 지원 | 필수 입력 | 기존 연결 파일/방법 |
|---|---|---|---|
| 신규 지역 | 기존 지역/이동/충돌 구현, 범용 맵 가져오기 미구현 | 지역 ID·명칭·크기·좌표계·진입/귀환점·통행 가능 타일·시설·해금·안전 출현 위치 | `desktop/travel.gd` NAMES/PLACES/arrive/walkable/valid, `world.gd` 이동 분기, `pixel_world.gd` draw_travel. 새 지역 ID 검증과 렌더 분기를 함께 점검 |
| NPC | 고정 제1장 NPC와 생활 NPC 경로 구현, 범용 NPC 편집기 없음 | ID·지역·좌표·대화 반경·역할·외형·알고 있는 사실/모르는 사실·일정·공개 이름 | `story/chapter1_dialogue.gd`/`chapter1_bridge.gd` 고정 NPC, `npc_life.gd` 생활 경로, `chapter1_content_assembly.gd` presentation. 다른 장은 기존 대화 어댑터와 명시적 역할 연결 필요 |
| 건물·조사 대상 | 일반 건물/실내와 등록형 조사 대상 구현 | 위치·외곽/충돌·문/접근점·지역·이름·사용 키·거리·선행 조건·우선순위·출처 | `world.gd` walkable, `house_interior.gd`, `pixel_world.gd`, `content/inspection_targets.gd`, 콘텐츠 어댑터. 표지판 marker만 추가해 건물/실내 구현 완료로 보지 않음 |
| 대화·선택지 | 세션/거리/생애/선행 증거 검사 구현 | 정확한 원문·화자·선택 ID/문구·조건·응답·종료·공개범위·출처·draft 여부 | `content/dialogue_content.gd`, 기존 `chapter1_dialogue_content.gd`, main의 choose_registered_dialogue. P5 원문 형식은 `record_episode_dialogue.json` 참조. NPC:choice route를 승인 장면에 연결 |
| 장면·장 진행 | 등록/의존/선택/장 전환/저장/UI 구현 | story/chapter/scene ID·버전·승인 상태·requires·choices·when·chapter.required·표현·완료 근거 | `main_story_contract.gd`, `main_story_director.gd` 재사용, `story_game_content.gd` entries에 정의/routes/presentation. 실제 production route 현재0 |
| 퀘스트 | 마을 납품 의뢰와 P5 절차/스토리 진행 구현, 범용 퀘스트 편집기 없음 | 의뢰인·수락/완료/반복·아이템 수량·보상·분기·실패·기한·목표 문구 | `village_requests.gd` JOBS/accept/deliver/valid, `travel.gd`, `record_episode.gd` 등 맞는 기존 기능 선택. scene 완료가 곧 아이템 보상 지급을 의미하지 않음 |
| 증거·추론 | 물리 증거/진술/보드/세라 검토 구현 | 승인된 증거 ID·대상·출처·fact/inference 구분·발견 조건·조합 입력·한정 결론·중복 정책 | `chapter1_investigation.gd`, `evidence_board_rules.gd`, `chapter1_rules.gd`, 기존 evidence/dialogue/inference 어댑터. E01/E05/E06/E07/E08/E13 및 I03/I04/I07 밖 신규 정본 ID는 별도 승인 필요 |
| 기록물 | 원본/사본/보관·허가·이력·입회·개인 진행의 원자적 저장 | 기록물 ID·원본/사본 관계·발견/현재 위치·작성/발급·소유/보관·열람/반출 권한·입회·관찰·공개 범위 | `features/records/record_rules.gd`, `record_archive.gd`, `story/record_episode.gd`/data/dialogue. 새 에피소드 정의·어댑터로 기존 계약 사용; 브란 회상을 일반 로그/세라 기록으로 복사 금지 |
| 이미지·스프라이트 | 기존 도트 절차적 렌더와 외형/장비 반영 구현, 범용 sprite manifest loader 없음 | 원본 파일·권리·크기·방향·프레임 배치·타이밍·발 기준점·피벗·투명도·팔레트·레이어·장비 부착점 | `character_detail.gd`, `animation.gd`, `pixel_world.gd`, `portrait.gd`, `chapter1_content_assembly.gd` presentation. PNG를 폴더에 넣는 것만으로 연결되지 않음. 승인 에셋에 한해 기존 렌더의 작은 바인딩 계획 작성 |
| 음악·연출 | 조사한 desktop GDScript/Scene에 AudioStream/AnimationPlayer/Tween 기반 공통 큐 등록 경로 없음 | 음원/권리·길이·루프 구간·볼륨·시작/중지·전환·우선순위, 연출 순서·카메라·입력 잠금/해제·스킵·중단 시 복구 | 현재 draft 텍스트 연출과 실제 실행 연출을 구분. 자료 접수 후 Godot의 기존 Node/Scene 기능으로 최소 연결 범위를 검토하며 이번에는 새 음악/컷신 시스템을 만들지 않음 |

주의: `pixel_world.draw_content_markers`의 현재 표시 지역은 village이며 보조 표식은 건물 충돌을 만들지 않는다. 다른 지역 NPC를 데이터만 등록하고 화면 표시 완료로 판단하지 않는다. 기본 맵 도형은 월드 좌표×16으로 그리지만 캐릭터는 별도 배율을 쓰므로 에셋 크기를 일률적으로16×16으로 제한하지 않는다.

## 최소 예제 — 기존 계약 설명, 실행 콘텐츠 추가 아님

### 기존 물리 증거 재사용
현재 등록된 행의 설명이다. 중복 추가하지 않는다.
```gdscript
{"owner":"chapter1.diary", "target":"last_promise", "logical":"E01"}
```
기존 조립 목록이 manifest/adapter/target을 만들고 `main.inspect_chapter1`→`InspectionTargets.execute`가 지역·거리·생애·기존 규칙을 확인한다. 새 대상은 위 행만 복사하지 말고 승인된 규칙·위치·출처 정의도 필요하다.

### 승인된 장면 연결의 최소 입력 틀
아래는 자료 전달용 틀이며 그대로 실행하는 파일이 아니다. `<...>`는 사용자가 제공할 승인 ID/원문이다. Chapter I에 메인 선행 조건을 부여하는 예제가 아니다.
```text
정의:
  id: <승인된 모듈 ID>
  version: <콘텐츠 버전>
  test_only: false
  chapters: [{id:<장 ID>, status:approved, required:[<필수 장면 ID>]}]
  scenes: [{id:<장면 ID>, chapter:<장 ID>, status:approved,
            requires:[], choices:[], when:{}}]
연결:
  kind: investigation | dialogue | evidence | record
  key: <기존 도메인에서 검증 가능한 대상/선택/증거쌍/행동>
  scene: <해당 장면 ID>
  choice: <승인된 고정 선택 ID 또는 빈 문자열>
표현:
  title: <이야기 이름>
  scenes: {<장면 ID>:<완료 행동 문구>}
  objectives: {<장면 ID>:<접근 가능한 목표 문구>}
  knowledge: {<장면 ID>:[<완료 후 공개할 승인된 사실>]}
근거: <출처 문서/커밋/결정 ID/정본 승인 범위>
```
`story_game_content.entries`는 definition/routes/presentation을 제공한다. 근거 문서는 별도 콘텐츠 문서에도 반드시 남긴다. 현재 기본 adapter metadata의 canon_sources는 P6 시스템 계약을 가리키며 새 스토리의 정본 승인을 대신하지 않는다. 신규 콘텐츠의 정확한 출처 전달은 기존 metadata 조립 지점의 작은 수정으로 연결해야 한다. 새 출처 필드를 넣었다는 것만으로 자동 검증된다고 주장하지 않는다.

P7 route 키: investigation은 기존 target ID, dialogue는 `npc_id:choice_id`, evidence는 정렬된 증거 ID쌍을 `:`로 연결, record는 기존 action이다. 검증된 선택→고정 scene/choice로 매핑하며 클라이언트가 scene 완료를 제출하지 않는다. 새 종류의 도메인 효과가 필요하면 기존 검증 지점과 작은 연결 범위를 먼저 명시한다.

### 기록·아트·음악 전달 최소 예
- 기록: `<ID>`, `<원본/사본>`, `<발견/현재 위치>`, `<작성/발급/소유/보관 주체>`, `<허가 조건>`, `<입회 조건>`, `<공개 가능 텍스트>`를 기존 record_rules 계약에 대응시킨다. 없는 기관이나 역사를 만들지 않는다.
- 아트: `<asset key> → <파일 경로>`, 프레임 크기/행열 순서/방향/FPS/발 기준점/장비 레이어/권리 파일을 제공한다. 실제 장면 ID와 에셋 파일명은 분리한다.
- 음악·연출: `<cue key> → <파일 경로>`, 트리거/종료/루프/볼륨/입력 복구/스킵 조건을 제공한다. 이는 입력 명세이며 현재 실행 가능한 큐 시스템이 있다는 뜻은 아니다.

## 제작 시작 전에 필요한 묶음
1. 첫 실제 플레이 구간의 정본 원문과 승인 결정: 시작/종료, 장소, NPC 지식, 대사/선택, 공개 가능한 사실, 미확정 범위.
2. 지역 배치도: 좌표계·경계·충돌·출입구·상호작용 접근점. 이렌 제1장/P5와 메인 스토리의 관계를 명시하되 미정이면 별도 유지.
3. 상태 전환표: 선행 조건→플레이어 행동→검증된 결과→다음 목표, 분기 및 반복/보상 정책.
4. 아트 원본과 사용 권리·프레임 명세. 음악/음향이 필요하면 원본과 권리·큐 시트. 자료 없는 부분을 임의 생성하지 않는다.
5. 첫 목표의 사람 QA 수락 기준. 사용자 저장이 아닌 독립 QA 월드에서 접근/표시/조작/저장 재개를 확인한다.

## 유지할 기술적 경계
v23 선택적 기록/진행 저장, 생애별 격리, 서버 권한, 비활성 보존, 실패 시 후보 상태 취소를 유지한다. 모듈 목록/버전 변경의 자동 이관은 없고 Runtime receipt는 모듈당1024개 제한이다. 새 콘텐츠가 있는 저장을 기존 실행본으로 편집하는 역방향 호환은 미검증이다. 서버 완료증명·Steam 인증·멀티 허브·사망 후 메인 스토리 계승은 별도 결정/작업이며 이번 제작 전환에서 구현하지 않는다.

검증·Git 기준은 [제작 전환 기준점](CONTENT_PRODUCTION_BASELINE.md), 기존 단계별 예제는 [콘텐츠 가이드](CONTENT_AUTHORING_GUIDE.md), 사람 QA는 [P7 QA](MANUAL_QA_P7.md)를 따른다.
