# 콘텐츠 등록 기반 — 2026-12-03
브랜치 codex/content-registration-foundation, 시작 efe8a72. 상태 TESTED(등록/합성 범위): 신규42, 전체1148 PASS. 실제 게임 연결은 미구현.

## 문서와 기존 Core 대조
origin/docs/story-canon-recovery HEAD ad3eea60808c88d96148e43248d12d32fde871cf를 fetch 후 고정 커밋으로 읽었다. README, CHAPTER_I_APPROVED_DECISIONS, STORY_SOURCE_RECONCILIATION, CONTENT_MODULE_CONTRACT를 확인했다. DEC-01/02/A~AC 31개 승인 복원은 설계 근거이며 이번 코드 콘텐츠로 이관하지 않는다. AD~AW, MS 상세,22장면, 결말은 구현하지 않는다. 최신 지시의 AD~AW 보류가 과거 handoff의 AW 구현 가능 해석보다 우선한다.
계약 원본: https://github.com/InoPiaN/Vestige/blob/ad3eea60808c88d96148e43248d12d32fde871cf/docs/story/CONTENT_MODULE_CONTRACT.md

| 요구 | 기존 재사용 / 이번 경계 |
|---|---|
| 수명/활성 순서/비활성 상태 보존 | ModuleRuntime 그대로 재사용 |
| 이벤트 중복/역할/상태 검증 | ModuleRuntime 그대로 재사용 |
| JSON 가능 값 | Runtime.json_value 재사용 |
| 저장/복원 | ModuleStore 그대로 재사용; v23 게임 경로 미연결 |
| 정의 등록/승인/버전 의존/참조 | 새 content/content_registry.gd, Core 밖 RefCounted |
| 어댑터 실행/입력·UI 등록 | 후속; 문자열 키만 검증, 임의 script load 없음 |

## 실제 API와 스키마
ContentRegistry.new(test_mode=false), register_batch(Array) -> {accepted,code,subject,order}, definition(content_id) -> 복사본.
Registry는 신뢰된 조립 코드가 소유하며 런타임 게임 상태나 저장 데이터를 소유하지 않는다. RPC로 노출하지 않는다. 프로덕션 여부는 생성 시 고정하고 클라이언트 인자를 받지 않는다. 생성/조회/등록에 파일 I/O·Node 활성·Signal 연결이 없다. 객체 수명 종료 시 메타데이터만 해제된다.

- content_id/adapter/정의ID: 소문자 영문 시작 점 구분 네임스페이스, 영문 소문자·숫자·밑줄 허용.
- content_version/state_schema_version: 별도의 양의 정수. 이번 정의 버전 호환은 inclusive min_version/max_version 정수 범위이며 SemVer 문자열 해석 없음.
- dependencies: {content_id,min_version,max_version} 배열. 누락/중복/자기 의존/순환/버전 불일치 거절.
- definitions: {id,type,approval_status} 배열. ID는 소유 content_id + '.' 접두사를 갖는다. type은 비어 있지 않은 문자열이며 실제 허용 의미는 콘텐츠 계약의 책임이다.
- references: {id,type} 배열. 정의 존재·유형 일치 필수. 외부 참조는 직접 dependencies에 소유 모듈이 선언되어야 한다. 전이 의존만으로 접근하지 않는다.
- approval_status: 등록은 approved만. draft/blocked 모듈 또는 정의가 하나라도 있으면 배치 전체 거절(부분 활성보다 보수적 정책).
- test_only: 필수 bool. 기본 production registry는 fixture를 거절. 테스트 registry에서도 비테스트 모듈이 테스트 모듈에 의존할 수 없다. 테스트 모드는 승인 검사를 우회하지 않는다.
- canon_sources: 비어 있지 않은 {path,decision_id,revision} 배열. 출처 문구의 존재만 검사하며 문서 사실/승인을 자동 인증하지 않는다. 합성 fixture는 명시적 가상 출처를 사용한다.
- state_scope: owner person/world, lifetime life/world, visibility private/public. person은 life, world는 world 수명만 허용한다. 메타데이터이며 실제 snapshot 비공개 처리나 생애 라우팅을 대신하지 않는다.
- migration: {policy:'reject_preserve'}. 자동 초기화/이관 함수는 없다.
- adapter: 신뢰된 조립 계층이 바인딩할 논리 키. 경로 로딩/팩토리 실행 없음. 실제 바인딩 시 module_id/dependencies/state_version과의 대조는 후속 계약이다.

## 원자성·이관·복구
기존 정의 복사본과 배치를 검증한 뒤 전체 성공 시에만 registry를 교체한다. 입력/조회는 deep copy. 실패는 구체 code/subject, 빈 order이며 기존 정의를 유지한다. ID 정렬 기반 위상 순서로 새 등록 ID만 반환한다. 기존 ID 업데이트/삭제 API는 이번 범위 밖이다.
실패한 배치의 부분 활성화가 없는 이유는 이 API가 어떤 Runtime도 활성화하지 않기 때문이다. Runtime 등록/초기화 자체의 트랜잭션이나 전체 활성 롤백을 새로 구현했다고 주장하지 않는다. 테스트 조립은 기존 Observation fixture를 반환 순서대로 직접 Runtime에 등록한다.
실게임 파일 변경 없음. 복구는 새 등록부·테스트 제거로 충분하며 세계 저장 이관/롤백이 필요 없다. main/story 조사/ENet/UI/Store/Core를 수정하지 않았다. 원격 문서 브랜치를 병합하지 않았다.

## 합성 검증
A 독립, B→A 및 typed reference, 입력 순서 독립, 증분 등록, 실패 배치 보존, 입력/출력 별칭 격리, 누락·순환·버전·중복·승인·스키마·잘못된 참조를 검사한다.
기존 Runtime/Observation으로 순서/재활성 훅/중복 이벤트/비활성 상태를 검사하고 ModuleStore로 임시 JSON 복원을 검사한다. 다른 Runtime의 초기 상태 격리는 확인하지만 실제 플레이어 생애/네트워크 권한 라우팅 및 실제 Signal 구독 어댑터 검증을 의미하지 않는다.
첫 직접 실행은 테스트 통과와 함께 sandbox의 macOS CA 접근 경고가 있었다. 전체 회귀는 권한 허용 환경에서 별도 실행했다. 최신 수치·로그는 TEST_REPORT 참조.

## 후속 범위
어댑터 메타데이터와 실제 GameModule 일치 검증, 조립 실패 시 비활성 신규 Runtime 폐기, owner/life 라우팅과 비공개 projection 계약을 먼저 설계한다. 실제 제1장 이관·탁본·메인 스토리 연결은 별도 작업이다. 콘텐츠 모듈을 추가할 수 있는 등록 기반은 마련했지만 실게임의 완전한 등록형 콘텐츠 확장은 아직 IN_PROGRESS다.
