# P5 임시 데이터 목록
2026-12-04. 기준 개발 브랜치 codex/p5-record-preservation. 기술 ID는 저장용 식별자이며 정본 증거 E/I ID가 아니다. provisional은 사용자가 개발 연결을 승인한 임시 표현·정책이라는 뜻이다. 대사 draft는 실제 기존 초안의 원문이며 최종 정본으로 승격하지 않는다.

| 기술 ID | 현재 임시 데이터 | 연결 콘텐츠 | 정본 승인 상태 | 추후 교체 대상 | 관련 파일 | 저장 호환 영향 |
|---|---|---|---|---|---|---|
| provisional.storm_records | 빈집 자료 보존 에피소드 | 등록/수명 | DEC-01~AC 구조 승인, 구현명 provisional | 공식 콘텐츠 표시명 | desktop/story/record_episode.gd | ID 유지. 모듈 이름만 바꿔 저장 상태를 초기화하지 않음 |
| provisional.storm_records.house | 마을17,4의 책장/장소 표식, 허가 후 패널 내부 조사 | 출입/목록/발견 | 복구된 관리 빈집 승인, 좌표·표현 provisional | 최종 집 외관·실내·동선 | record_episode_data.gd / chapter1_content_assembly.gd / pixel_world.gd | 좌표/아트 교체는 ID 유지. 별도 실내 room 추가 시 이동/저장 계약 검토 |
| provisional.storm_records.rubbing_original | 낡은 묘비 탁본 원본 | 발견/이관/재열람 | E/K/W~AC 승인, 기술 ID provisional | 최종 표시명·아트 | record_episode.gd / record_episode_data.gd | instance ID 고정. 인벤토리에 다른 실물을 중복 생성하지 않음 |
| provisional.rubbing | 탁본 종류 | 원본 정의 | 탁본 종류 승인, 타입키 provisional | 정식 자료 사전 연결 | record_episode.gd | 정의 ID 교체는 명시적 이관 필요 |
| provisional.storm_records.custody | 세라의 보관 공간, 기존 세라 좌표12,4.5 | 보관/입회 | 보관 역할 승인, 공간 표현 provisional | 최종 보관 공간·자산 | record_episode_data.gd | 논리 위치 ID 유지 시 진행 보존 |
| provisional.role.house_keeper | 빈집 보관 책임 역할, 인물 없음 | 최초 보관 | 관리됨 승인, 구체 관리자 unresolved | 승인된 담당자 참조 | record_episode.gd | 실명 변경 대신 참조 매핑. 소유권 자동 변경 금지 |
| provisional.role.custodian | 세라에 연결되는 보관 역할 | 이관/입회 | 세라 보관 승인, 기술키 provisional | 역할 사전 참조 | record_episode_data.gd | key 유지, 표시 교체 무영향 |
| provisional.authority.records | 이름 없는 공식 기록·보존 권한 주체 | 서면 반출 허가 | X/Y 승인, 기관명·소속 unresolved | 승인된 권한 메타데이터 | record_episode_data.gd | 발급 이력의 stable ID 유지. 기관 역사/구성원 생성 안 함 |
| provisional.permission_document | 서면 허가 종류 | 승인 근거 | Y/Z 승인, 양식 provisional | 최종 문서 표현 | record_episode.gd | 원본/사본 구분 유지 |
| provisional.permit_original.{scope} | 허가서 원본, 발급 주체 보관 | 개인 생애별 허가 | Z 승인, 발급 프로세스 provisional | 승인 UI·인증 절차 | record_episode.gd | scope=actor:life 해시. 기존 원본 ID 유지 |
| provisional.permit_copy.{scope} | 허가서 확인 사본, 세라 보관 | 허가 조회 | Z 승인, 인증 방식 unresolved | 사본 확인 UI | record_episode.gd | original 참조 유지 |
| provisional.move.{scope} / provisional.read.{scope} | 별도 반출·입회 열람 허가 | 권한 | W~AA 승인, 발급 정책 provisional | 만료/재발급 세부 정책 | record_episode.gd | life·권한·허가 사용 이력 이관 필요. 표현 교체는 무영향 |
| flags의 accepted/entered/listed/discovered/... | actor/life별 boolean 진행 | 에피소드 | 진행 기술 상태, 정본 지식 ID 아님 | 공식 상태 스키마 | record_archive.gd / record_episode.gd | 이름 변경 시 이관 필수. 대사 변경으로 리셋 금지 |
| provisional.dialogue.* | 기존 초안에서 선별한22문장/연출 | 대화 | draft, approved_premise_only | 승인된 최종 대사·연출 | record_episode_dialogue.json | 저장에는 본문/문장 ID 없음. 교체해도 진행 유지 |
| 진행 안내 ACTIONS/LABELS/guidance | 클릭 행동·다음 목적지 안내 | 화면 | provisional, NPC 발화 아님 | 최종 UI 문구 | record_episode_data.gd / record_episode.gd | 상태키와 분리, 무영향 |
| synthetic.* | 합성 원본/사본/권한 | 자동 검사만 | test_only; 세계관 아님 | 교체 불필요 | tests/fixtures/record_fixture.gd | production 등록 안 함 |

자료 목록에 실제로 연결하는 세계관 물품은 승인된 탁본 하나뿐이다. listed는 조사 착수·목록 작업 완료 플래그이며 다른 물품/비문을 창작하지 않는다. 테스트용 원본·사본은 production 에피소드 목록에 노출하지 않는다. 빈집은 이렌의 집 E01 표식과 별개이며 이전 주민/소유자를 이렌으로 확정하지 않는다.

## 구현 정책과 미결정 구분
- 허가 확인은 보고 후 서버 규칙이 추상 권한 주체의 문서 원본/사본을 생성·검증하는 provisional 정책이다. 세라가 발급 기관이거나 소유자라는 뜻이 아니다. 사본 인증 양식은 묘사하지 않는다.
- 최초 재열람은 생애별1회 기술 플래그, 세계 원본은 하나. 이미 타인이 이관하면 후속 조사자는 보관을 확인한다. 공유 여부 선택은 목록 보고와 독립이며 보고 후에도 선택할 수 있다. 이 정책들은 정본 사건의 새로운 사실이 아니다.
- observed/history는 중복 방지·복원용 비공개 기술 진행이다. DEC-02AD의 공식 목록/보존 기록/수첩 기록 위치는 선택하지 않았다. 손상 서술을 새 증거/일지에 쓰지 않는다.
- 입회는60초 transient 세션. 이동/종료/재접속/새 생애/모듈 활성세대 변경 후 재발급. 실제 보관함·입회 애니메이션은 임시 패널 표현이다.
- 새 건물 collider/실내 이동 맵은 아직 추가하지 않았다. 허가된 내부 조사는 위치 기반 패널로 표현한다. 최종 실내 구현은 공간·충돌·기존 이동 검증이 필요하다.

## 대사 출처
아래 표와 JSON 각 행에 고정 원문 출처를 기록한다. 기준 `ad81304aceacdb8e0808bcbee8859e7926408b73`, 최신 정본 대조 `ad3eea60808c88d96148e43248d12d32fde871cf`.
초기 후보B/C, 격한 독설 중심 초기안, E01만으로 상세 회상을 여는 초안, 허가 전 원본을 들고 보여주는 연출, 제작자 인지·손상 원인을 확정하는 대목은 미사용. 원문 지시의 과거 '미구현' 표시는 역사적 상태이며 이번 사용자의 초안 연결 승인이 적용된다.

| 기술 ID | 원문 문서:행 | 관련 결정 | 상태 |
|---|---|---|---|
| provisional.dialogue.accept.0 | docs/story/CHAPTER1_BRAN_IRENE_STORM_SCENE_DRAFT.md:839 | DEC-02L, DEC-02N, DEC-02O | draft / approved_premise_only |
| provisional.dialogue.accept.1 | docs/story/CHAPTER1_BRAN_IRENE_STORM_SCENE_DRAFT.md:843 | DEC-02L, DEC-02N, DEC-02O | draft / approved_premise_only |
| provisional.dialogue.accept.2 | docs/story/CHAPTER1_BRAN_IRENE_STORM_SCENE_DRAFT.md:847 | DEC-02L, DEC-02N, DEC-02O | draft / approved_premise_only |
| provisional.dialogue.recall.0 | docs/story/CHAPTER1_BRAN_IRENE_STORM_SCENE_DRAFT.md:869 | DEC-02, DEC-02A, DEC-02B, DEC-02C, DEC-02D | draft / approved_premise_only |
| provisional.dialogue.recall.1 | docs/story/CHAPTER1_BRAN_IRENE_STORM_SCENE_DRAFT.md:873 | DEC-02, DEC-02A, DEC-02B, DEC-02C, DEC-02D | draft / approved_premise_only |
| provisional.dialogue.report.0 | docs/story/CHAPTER1_BRAN_IRENE_STORM_SCENE_DRAFT.md:1260 | DEC-02P, DEC-02U, DEC-02V | draft / approved_premise_only |
| provisional.dialogue.report.1 | docs/story/CHAPTER1_BRAN_IRENE_STORM_SCENE_DRAFT.md:1262 | DEC-02P, DEC-02U, DEC-02V | draft / approved_premise_only |
| provisional.dialogue.report_shared.0 | docs/story/CHAPTER1_BRAN_IRENE_STORM_SCENE_DRAFT.md:1210 | DEC-02P, DEC-02S, DEC-02T, DEC-02U, DEC-02V | draft / approved_premise_only |
| provisional.dialogue.report_shared.1 | docs/story/CHAPTER1_BRAN_IRENE_STORM_SCENE_DRAFT.md:1274 | DEC-02P, DEC-02S, DEC-02T, DEC-02U, DEC-02V | draft / approved_premise_only |
| provisional.dialogue.report_shared.2 | docs/story/CHAPTER1_BRAN_IRENE_STORM_SCENE_DRAFT.md:1278 | DEC-02P, DEC-02S, DEC-02T, DEC-02U, DEC-02V | draft / approved_premise_only |
| provisional.dialogue.share.0 | docs/story/CHAPTER1_BRAN_IRENE_STORM_SCENE_DRAFT.md:1274 | DEC-02Q, DEC-02R, DEC-02S, DEC-02T | draft / approved_premise_only |
| provisional.dialogue.share.1 | docs/story/CHAPTER1_BRAN_IRENE_STORM_SCENE_DRAFT.md:1276 | DEC-02Q, DEC-02R, DEC-02S, DEC-02T | draft / approved_premise_only |
| provisional.dialogue.permit.0 | docs/story/CHAPTER1_BRAN_IRENE_STORM_SCENE_DRAFT.md:1438 | DEC-02W, DEC-02X, DEC-02Y | draft / approved_premise_only |
| provisional.dialogue.permit.1 | docs/story/CHAPTER1_BRAN_IRENE_STORM_SCENE_DRAFT.md:1444 | DEC-02W, DEC-02X, DEC-02Y | draft / approved_premise_only |
| provisional.dialogue.transfer.0 | docs/story/CHAPTER1_BRAN_IRENE_STORM_SCENE_DRAFT.md:1495 | DEC-02W, DEC-02Z | draft / approved_premise_only |
| provisional.dialogue.transfer.1 | docs/story/CHAPTER1_BRAN_IRENE_STORM_SCENE_DRAFT.md:1499 | DEC-02W, DEC-02Z | draft / approved_premise_only |
| provisional.dialogue.review.0 | docs/story/CHAPTER1_BRAN_IRENE_STORM_SCENE_DRAFT.md:1546 | DEC-02AA | draft / approved_premise_only |
| provisional.dialogue.review.1 | docs/story/CHAPTER1_BRAN_IRENE_STORM_SCENE_DRAFT.md:1550 | DEC-02AA | draft / approved_premise_only |
| provisional.dialogue.observe.0 | docs/story/CHAPTER1_BRAN_IRENE_STORM_SCENE_DRAFT.md:1634 | DEC-02AB, DEC-02AC | draft / approved_premise_only |
| provisional.dialogue.observe.1 | docs/story/CHAPTER1_BRAN_IRENE_STORM_SCENE_DRAFT.md:1636 | DEC-02AB, DEC-02AC | draft / approved_premise_only |
| provisional.dialogue.observe.2 | docs/story/CHAPTER1_BRAN_IRENE_STORM_SCENE_DRAFT.md:1638 | DEC-02AB, DEC-02AC | draft / approved_premise_only |
| provisional.dialogue.observe.3 | docs/story/CHAPTER1_BRAN_IRENE_STORM_SCENE_DRAFT.md:1642 | DEC-02AB, DEC-02AC | draft / approved_premise_only |
