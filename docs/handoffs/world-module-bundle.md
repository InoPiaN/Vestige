# 월드·모듈 통합 저장 envelope 이관 실험
2026-11-28 · codex/core-module-persistence · 기준b4b4c59.

## 구현 범위
기존 v23을 읽어 새 목적지에만 통합 bundle을 생성하는 실험용 어댑터를 구현했다. production main/world/world_store, 기존 사용자 파일, 자동 저장/RPC는 변경하지 않았다. 실제 게임 연결은 아직 미착수다.
구조는 {format:vestige.world_modules,envelope_version:1,world:<v23>,modules:<Runtime format1>}다. 기존 world.version을24로 올리지 않는다. 새 파일을 구앱에 직접 전달하지 않는다.
WorldModuleBundle은 persistence 구성 계층이며 WorldStore.valid와 Runtime 검증을 함께 호출한다. Core가 콘텐츠를 알게 만드는 역참조를 추가하지 않았다. 기존 Godot JSON/FileAccess/DirAccess와 두 validator를 재사용했다.

## 인터페이스·소유권
- pack(world,runtime): single/server의 현재 월드 복사본+모듈 snapshot 생성. 모든 값은 JSON 계약을 만족해야 한다. 기존 월드의 StringName 키는 어댑터에서만 문자열로 정규화하며 Object/Vector 등은 먼저 거부한다. Core 계약은 완화하지 않는다.
- valid(bundle,runtime): format/version, v23 월드, 등록 모듈/상태 버전을 전체 검사.
- export_v23_copy(source,new_directory,runtime): 원본은 read-only. 새 디렉터리 생성이 실패하면 중단. bundle.json.tmp 쓰기·flush·재검증 후 bundle.json으로 rename. 이미 존재하는 목적지는 덮어쓰지 않는다.
- restore_world(bundle,runtime): 전체 검증 후 비활성 Runtime에 복원하고 분리된 world 복사본 반환. 실패 시 {}를 반환하므로 호출자는 기존 world를 교체하면 안 된다.
모듈 상태는 호출자가 등록·구성한 Runtime에서 온다. 기존 story/인벤토리 등을 자동으로 모듈 상태로 옮기는 의미 변환은 구현하지 않았다. world 안의 기존 데이터 소유권은 유지한다.

## 변경 파일
신규 desktop/persistence/world_module_bundle.gd, desktop/tests/test_world_module_bundle.gd.
설계 docs/CORE_PERSISTENCE_PLAN.md 갱신 및 계약/로드맵/의존성/handoff/검증 로그 추가. 기존 게임 런타임과 Core 코드 수정 없음.

## 검증
Godot 전체1106 PASS(이전1086+신규20), 실패0. 합성 v23 fixture에 실제 제1장 증거를 포함하고 파일을 통해 확인했다.
신규 검사는 원본/백업 byte 보존, 기존 목적지 거부, world+module receipt 동시 보존, 반환 복사본 분리, duplicate 방지, 활성 Runtime 복원 거부, 잘못된 world로 인한 부분 복원 방지, 미래 모듈/외부 envelope 버전, 비JSON 값, 미등록/누락 모듈, 비활성 상태 보존, client export 차단, 손상/미래 원본 보존, v23 원본 재사용을 포함한다.
초기 검사에서 기존 메모리 월드의 StringName 키가 엄격한 JSON 계약과 달라 비활성 모듈 export 검사가 실패했다. 구성 어댑터에서 기존 월드의 문자열 키 표현만 정규화하도록 수정한 뒤 전체 검사를 다시 실행했다.
로그는 docs/architecture/validation/world-module-bundle-rules.txt. git diff --check 통과. 이번 변경은 기존 게임에 연결되지 않아 실제 ENet/GUI 검사를 반복하지 않았다. 이전 독립 모듈 프로브 재시작 결과와 구분한다.

## 제한·실패·롤백
동일 envelope가 세계와 모듈의 데이터 단위를 묶지만, 실제 게임의 시뮬레이션 정지/스냅샷 시점·동시 저장 writer 문제까지 해결한 것은 아니다. 기존 게임 연결 시 일관된 checkpoint 경계가 필요하다.
목적지 생성 이후 쓰기 실패하면 새 디렉터리/임시 파일이 남을 수 있다. 자동 삭제하거나 재시도 시 덮어쓰지 않는다. 새 목적지로 다시 시도한다. filesystem fsync/전원 손실 내구성, 백업 복구, 다중 writer는 미구현이다.
v1~22 직접 이관은 하지 않는다. 미래/미등록 모듈을 조용히 무시하지 않고 거부한다. 사용자 저장은 테스트에 사용하지 않았다.
롤백은 보존한 v23 원본으로 구앱을 여는 것이다. 새 bundle에서 진행한 결과를 v23으로 역변환하는 기능은 없으며 해당 진행은 롤백 원본에 반영되지 않는다.

## 다음 단계
production 교체 전에 통합 envelope 저장소의 primary/backup 복구·실패 시 원본 보존·버전 판별 계약을 확정하고 합성 fixture로 검증한다. 그 뒤 명시적 선택 경로에서 실제 게임 checkpoint/로드를 연결한다. 기존 v23 파일을 자동 이관하거나 같은 경로에 덮어쓰지 않는다.
상태: 통합 envelope 설계·복사 이관 실험 검증 완료. 실제 게임 연결·통합 서버 재시작·기존 사용자 저장 이관은 미착수. 이번 작업은 로컬 커밋만 수행하며 원격 push/병합/빌드 없음.
