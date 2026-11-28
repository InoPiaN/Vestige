# Core 독립 저장·서버 재시작 검증
2026-11-28 마무리. 구현/실행 로그는2026-11-24 작업에서 확보했고, 재개 시 코드·작업 트리·검사 로그가 그대로 보존됐음을 확인했다.

## 브랜치·범위
codex/core-module-persistence, 시작 커밋f56d7bf. 이전에 분리한 작업 브랜치의 미커밋 구현을 이어서 마무리했다. feature/core-modular-architecture나 main에 작업을 덮어쓰지 않았다. 이번은 로컬 커밋이며 main은0647798, 원격 push/PR/병합 없음.
P1 독립 모듈 지속성은 구현·검증 완료. 실제 게임 월드+Core 통합 저장 및 P1 전체는 진행 중이다.

## 분석·결합 문제와 설계
기존 world_store는 게임/콘텐츠 validator를 직접 참조한다. 이를 Core에서 재사용하면 의존 방향이 뒤집힌다. 기존 main/world/store를 바꾸는 대신 독립 모듈 envelope만 읽고 쓰는 최소 ModuleStore를 추가했다. Godot JSON/FileAccess/DirAccess와 기존 Runtime validator를 재사용한다.
기존 게임 v23과 별도 파일을 동시에 쓰는 sidecar 운영은 도입하지 않았다. 서로 다른 파일의 저장 성공 시점이 달라질 수 있으므로, 실제 이관 시에는 world+modules를 한 envelope로 묶는 방안을 먼저 검토해야 한다. 상세 계획은 CORE_PERSISTENCE_PLAN.md.

## 인터페이스와 파일
- desktop/core/module_runtime.gd: 기존 복원 검증을 _validated_snapshot으로 추출. accepts_snapshot은 상태 변경 없이 검증, can_checkpoint는 single/server 및 비재진입 상태 확인. restore는 전체 검증 후 메모리 원자적 적용을 유지.
- desktop/core/module_store.gd: save/runtime.restore를 연결. 새/기존 파일을 검증하고 .tmp 기록·재검증 후 rename. 손상/미래 버전/등록 모듈 불일치 파일을 덮어쓰지 않음. restore는 활성화 전 수행.
- desktop/tests/test_module_store.gd: 신규14개 검사.
- desktop/tests/network_module_restart.gd: localhost:27181 전용 실제 ENet 프로브. 기존 테스트용 observation module을 주입하며 Core는 콘텐츠를 모름.
- scripts/verify_module_restart.py: 합성 저장 파일로 첫 서버+클라이언트 → 서버 강제 종료 → 새 서버+재접속 클라이언트 순서를 수행.
- 설계·계약·로드맵·handoff·검증 로그 갱신.

## 검사 결과
전체1086 PASS(기존1072+신규14), 실패0. 기존 Runtime45개 검사도 유지했다. 재개 시 git diff --check 통과.
신규 검사는 파일 없음, 저장/복원, 상태·중복 영수증 보존, 활성 Runtime 복원 차단, staging 실패 후 원본 byte 보존/재시도, client 쓰기 차단, 미래 형식/손상 파일 보존, 복원 실패 시 메모리 보존, 비활성 모듈 저장, Signal 중 재진입 저장 차단을 포함한다.
실제 ENet 테스트에서 첫 이벤트를 저장하고 성공 응답을 받은 뒤 서버 프로세스를 kill했다. 새 서버는 같은 파일에서 상태와 처리 ID를 복원했다. 재접속한 클라이언트의 같은 이벤트는 거부됐고, 두 번째 이벤트는 추가되어 최종 observed=[first,second], processed_event_ids=[one,two]를 확인했다. SCRIPT ERROR/송신 채널 오류 없음.
기존 실제 게임 서버는 이번에 재시작하지 않았다. 이는 모듈 전용 프로브의 검증이며 게임 전체 접속→이동→상호작용→저장→재시작 완료로 표시하지 않는다. UI/그래픽/기존 ENet 경로를 변경하지 않아 별도 화면 검사를 반복하지 않았다.

## 제한·미구현
- 전원 손실/fsync 보장, 쓰기 도중 강제 종료, 여러 writer, 자동 backup 복원은 미검증/미구현. 검증한 kill은 저장 성공 응답 이후다.
- 모듈별 상태 버전 migrator, 백업/복구 정책, 오류 상세 분류는 미구현이다.
- JSON 숫자 형식은 읽을 때 float가 될 수 있다. 모듈 validator는 선언한 JSON 계약에 맞춰 유효한 정수값 표현을 허용하거나 명시적 변환을 설계해야 한다. 모든 임의 모듈이 자동 직렬화된다는 보장은 없다.
- Runtime은 모듈별 성공 이벤트 ID1024개 제한을 유지한다. 장기 운영용 저널 압축/영구 outbox는 별도 설계 필요.
- 프로브는 테스트용이며 사용자 인증·다수 인물 권한·게임 snapshot 비공개 정책을 구현한 서버가 아니다. production main에서 사용하지 않는다.

## 보존·다음 단계
사용자 저장·원본 스태시·다른 worktree 변경을 보존했고 실행본/이미지를 생성하거나 삭제하지 않았다.
다음은 기존 v23 원본을 보존하는 world+modules 통합 envelope 이관 설계다. 구버전 읽기, 미래 버전 거절, 모듈 비활성/누락, 실패 시 복구·롤백 정책과 합성 fixture 검증을 먼저 진행한다. 승인 없이 기존 사용자 파일을 새 포맷으로 교체하지 않는다.
