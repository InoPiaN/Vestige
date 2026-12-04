> 구현 현황(2026-12-04): 이 문서는 당시 설계안이다. 사용자 P5 구현 승인에 따라 optional v23 record_archive+기존 WorldStore를 선택했고, ModuleStore는 합성 검증에 재사용했다. [최종 구현/한계](../handoffs/p5-record-episode.md)가 아래 계획을 보충한다. 기존 Core 변경0, 별도 sidecar 없음.

# P5-A 공통 기록 보존 계약 — 설계 제안
2026-12-04. 상태 planned(검토용 상세 설계), 코드/테스트 미구현. 기준60136a0.
정본은 `ad3eea60808c88d96148e43248d12d32fde871cf:docs/story/CHAPTER_I_APPROVED_DECISIONS.md`의 DEC-01~DEC-02AC. 해당 문서의 원본/사본·보관·허가·입회 원칙만 사용한다. 구현용 필드/상태명은 기술 제안이며 신규 증거 ID/대사/서사 사실이 아니다.

## 소유와 재사용 경계
- Core는 수정하지 않는 방향. ModuleRuntime/GameModule의 수명·상태 복사·권한·Signal·receipt와 ModuleStore 검증을 재사용한다. 기록/허가 의미는 Feature/Content에 둔다.
- ContentRegistry.register_batch와 ContentBinding.build로 명시적 조립. 기존 approved/source/dependency/reference 검증 활용. 정의의 승인과 이 설계 승인/구현 상태를 혼동하지 않는다.
- 공통 기록 원장: world 수명, authority 소유, 기본 private. 물건은 생애가 끝나도 남는다. 개인별 허가/발견/열람 결과는 actor+life에 묶고 새로운 생애로 자동 승계하지 않는다.
- 개인 에피소드 진행: person/life/private 별도 상태. 세션은 기존 main이 소유하는 일시 상태로 저장하지 않는다. 메타데이터 state_scope만으로 권한/공개 필터가 구현되지 않으므로 서비스에서 강제한다.
- 기록 서비스는 위치/보관/권한 상태의 유일한 쓰기 경로다. 월드 인벤토리와 기록 원장에 같은 실물을 독립적으로 만들어 이중 소유하게 하지 않는다. 실제 인벤토리 연결은 기존 물품 instance 계약 조사 후 한쪽을 권위, 다른 쪽을 투영으로 둔다.
- 기존 조사·대화·추론 어댑터, 사망/유품 investigation 모듈을 덮어쓰지 않는다. 공통 저장소/Registry/Bus/Autoload를 새로 만들지 않는다.

## 개념 스키마(아직 production 정의 아님)
| 엔터티/필드 | 의미와 검증 |
|---|---|
| record_definition_id / artifact_instance_id | 콘텐츠 정의와 authority가 발급하는 세계 내 실물 식별자. 재열람/재접속에도 같은 실물 ID 유지 |
| form: original/copy, original_instance_id | 원본은 부모 없음, 사본은 존재하는 원본 참조. 자기 참조/순환/다른 유형 참조 거절. 원본은 복제되어 두 위치에 존재할 수 없음 |
| discovery_place_ref / current_location_ref | 최초 발견 장소 불변, 현재 위치는 인수인계 성공 때만 변경 |
| author_ref / issuer_ref | 작성자와 공식 문서 발급자를 분리. 미확정이면 null+unresolved; NPC를 추측해 채우지 않음 |
| owner_ref / custodian_ref | 소유권과 보관 책임 별개. 이관은 보관/위치 변경이며 소유권 변경 아님. 소유자 미확정이어도 별도로 승인된 보관 절차만 허용 |
| provenance[] | 관찰/생성/사본 발급/이관 이력: event_id, 이전/이후 위치, 수행 actor/life, world_time, 근거 permission_ref |
| permission_id, resource_ref, subject_ref | 특정 실물과 대상 생애/승인된 담당 주체에 한정. 실제 허가 범위를 서버에서 조회 |
| actions / validity / status | read, remove, transfer, witness_read를 구분. 유효 기간 미지정은 콘텐츠 정책 결정 필요. 미발급/유효/취소/사용완료. 반출 허가가 자유 재열람 권한이 되지 않음 |
| issuer_authority_ref / approval_history[] | 공식 허가권자와 승인/취소 이력. NPC 주장이나 선택지 클릭만으로 공식 권한 생성 금지 |
| permit_original_ref / permit_copy_ref | 허가서 원본과 확인 가능한 사본 각각 독립 실물. 확인용 사본 자체가 위조 가능한 승인 근거가 아님; authority 원장의 유효 허가와 대조 |
| witness_session | actor/life, 담당자, 실물, 장소, 세션 토큰, 만료, 입회 여부. 일시 상태이며 거리/생존/입회 상실 즉시 무효 |
| observation | 관찰자 life, 실물, 관찰 시각/장소, 승인된 특징 정의 참조, observation_kind=physical. 원인/범인/정확한 손상 시점 필드 없음 |
| visibility / access_policy_ref | 기본 비공개. 개인/담당자/공개용으로 허용 필드만 투영. 소유/보관/공개 권한을 동일시하지 않음 |
| schema_version / revision | 저장 스키마와 동시 변경 버전. 콘텐츠 버전과 별개 |

기술 식별자 발급은 서버/싱글 authority만 한다. 클라이언트가 보낸 instance_id는 조회 요청이지 생성 권한이 아니다. 정본이 모르는 작성자·소유자·허가 주체의 이름/정확한 장소는 unresolved 참조로 남기고 production 등록을 보류한다. 알려지지 않은 소유권을 세라에게 자동 부여하지 않는다.

## 요청·오류·멱등성
제안 요청 구조: request_id, content_id, action, artifact_instance_id, expected_revision, request_life, session_token. actor/역할은 전송값을 믿지 않고 현재 peer 매핑에서 얻는다. 클라이언트는 완료 상태·공식 승인·관찰 결과·현재 위치를 제출할 수 없다.
처리 순서: 등록/활성 → authority/현재 생애 → 지역·거리·인증 세션 → 선행조건 → 실물 revision/허가 범위·담당자·입회 → 후보 상태 검증 → 원자 적용 → 저장 완료 여부 전달 → 허용 범위 이벤트/화면 투영.
같은 request_id를 같은 생애가 재전송하면 이전 결과를 반환하고 다시 이동/관찰하지 않는다. 같은 ID에 다른 payload는 거절. Runtime의 제한된 receipt 목록만 믿지 않고, 단일 원본 위치·이미 완료한 이관/관찰의 도메인 불변식으로 오래된 중복도 방어한다. 동시 반출은 revision compare-and-set로 하나만 성공해야 한다.
개발용 code: unregistered/inactive/authority/life_mismatch/session/distance/prerequisite/permission/revision_conflict/already_applied/save_pending/unsupported_schema. 일반 UI에는 내부 ID·비공개 문구 없이 현재 가능한 행동만 표시한다. 미공개 실물 존재 여부가 에러로 드러나지 않게 한다.

## 보존·개인정보·이벤트
자료 목록과 회상 공유는 별도 상태다. 개인 에피소드에는 회상을 들었는지/공유했는지의 최소 플래그만 저장하는 안을 제안한다. **브란의 사적 회상 텍스트·요약·세부 내용은 세라 자료 목록, NPC 기억 저장, 일지 자동생성, 이벤트 payload, 디버그 로그, 네트워크 공개 snapshot에 넣지 않는다.** 공식 기록에는 공유 플래그도 넣지 않는다. 브란에 대한 자동 관계 변화/알림 이벤트도 발행하지 않는다.
승인된 대사가 나중에 제공되더라도 현재 대화 표시용 읽기 전용 소스와 게임 내 영구 기록은 구분한다. 로그에는 요청 성공/실패 코드만, payload나 회상 내용을 덤프하지 않는다. 사적인 플래그는 본인 외 snapshot에서 제거한다.
입회는 저장된 true 플래그만으로 재사용하지 않는다. 저장 후 재실행/재접속/생애 변경/비활성화 시 세션을 폐기하고 다시 발급한다. 관찰 완료 이력과 원본 보관 이력은 남는다. 다른 생애에는 새 열람 권한이 필요하다.

## 저장 경계: 실제 미완료 부분
현재 P4 상태는 v23 world.people[actor].story에 있다. ModuleStore는 독립 실험 저장이고 WorldModuleBundle은 복사 이관 도구이며 실제 게임 autosave에 연결되지 않았다. ModuleRuntime.restore는 모듈 집합/버전 일치를 요구한다. 미설치 모듈의 데이터를 자동 보존·무시하는 호환 로더는 아직 없다.
따라서 P5 원장을 지금 임의 sidecar로 쓰거나 기존 story에 삽입하지 않는다. 우선 합성 fixture에서 Runtime 소유 상태/ModuleStore를 재사용하고 실제 저장 연결은 별도 구현 승인 게이트로 둔다. 같은 일관된 snapshot에 실물 이동·허가 소비·개인 진행이 들어가야 한다. world와 module을 따로 저장하여 절반만 성공하는 구현 금지.
권장 후속: 기존 WorldModuleBundle의 검증/복사 틀을 확장할 수 있는지 검토하고 backup/복구/실패 원자성/모듈 미설치 보존/재시도 정책을 먼저 확정한다. v23→새 저장 계약은 명시적 승인과 복사 이관이 선행된다. Core의 여러 모듈 원자 변이가 현재 제공된다고 가정하지 않는다. Feature의 후보 집계/검증 후 단일 커밋 경계를 설계·실패 주입 검증해야 한다. 지속성 계약 전 실제 콘텐츠 활성화는 보류한다.
저장 실패 시 성공/공식 이관 완료를 선언하지 않고 pending을 표시한다. SaveCheckpoint의 재시도 개념을 재사용하되 실패한 행동을 다시 수행해 중복 이관하지 않는다. 이전 디스크 상태로 재시작했으면 반쯤 이관된 상태가 아닌 검증된 한 상태만 복원한다.

## 구현 후보 파일(이번에 생성하지 않음)
- desktop/features/records/record_rules.gd: 콘텐츠 이름 없는 실물/사본/허가/이관/관찰 불변식.
- desktop/features/records/record_state_contract.gd: 스키마/typed references/허용 projection, 회상 payload 금지.
- desktop/content/record_content.gd: 기존 InteractionContent 기반 상태·권한 어댑터. Binding이 해당 base 인스턴스를 요구하므로 완전히 별개 Manager를 만들지 않는다.
- desktop/story/chapter1_records_assembly.gd 및 chapter1_records_content.gd: 승인 DEC 매핑/명시적 등록/기존 NPC 역할 연결. Core에 탁본·NPC 이름 없음.
- desktop/persistence/world_module_bundle.gd: 별도 승인 이후에만 지속성 연결 검토. main.gd의 composition 및 snapshot은 필요한 최소 변경 범위를 먼저 기록.
- desktop/tests/test_record_contract.gd, test_record_authority.gd, test_record_persistence.gd 및 합성 fixture: 후속 구현 시 생성.

## 향후 검사와 승인 기준
1. 합성 원본/사본/허가: 중복ID·참조누락·순환·issuer/owner/custodian 혼동 거절.
2. 읽기/반출/이관/입회 권한 분리, 만료/취소/위조/이전 생애/다른 플레이어 요청 거절.
3. 동시2클라이언트 반출·지연/재전송·재접속·서버재시작에서 원본 위치 단일성.
4. 비활성화/재활성화 및 없는 모듈 데이터 보존, 호환 불명확 시 원본을 덮지 않고 실패.
5. 이동과 개인 진행 사이 실패 주입, 저장 실패/재시도/손상 primary·backup·미래 schema 복구. 사용자 저장 금지.
6. 회상 canary 문자열을 넣은 합성 대화 후 문서·일지·이벤트·로그·타인 snapshot·세라 상태에 문자열/요약이 없는지 확인. 공유 플래그도 공개하지 않음.
7. 기존1320 회귀와 실제 ENet를 유지하고 신규 수를 별도 집계. 아직 테스트 파일/검사 실행 없음.
