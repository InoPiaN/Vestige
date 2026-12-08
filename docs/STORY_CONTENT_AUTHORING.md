> P7 갱신 (2026-12-08): 아래 P6의 실제 게임 저장/UI/접속 미연결 설명은 당시 상태다. 현재는 기존 v23의 선택적 story_archive, main의 검증된 상호작용과 N수첩 및 접속 계약에 연결됐다. 제작용 장면 승인 매핑과 서버 완료증명 발급자는 여전히 보류. [최신 추가 절차/호환성](P7_INTEGRATION_BASELINE.md), [검증](handoffs/p7-story-game-integration.md).

# 스토리 진행 콘텐츠 연결 가이드 — P6

상태: 콘텐츠 계층과 분리된 저장/ENet 합성 검증 완료. 실제 게임의 자동저장·허브·UI 연결은 미구현. `main_story_catalog.gd`는 개발용 차단 골격이며 production 조립 목록에 없다.

## 정의와 등록
`tests/fixtures/story_progress_fixture.gd`가 최소 실행 예제다. 실제 콘텐츠 파일에서는 test_only=false 및 정본 출처를 사용하되 승인되지 않은 장면은 placeholder/blocked로 둔다. 테스트용 승인 표기를 정본 승인으로 해석하지 않는다.

- story: 고유 id, 양의 정수 version, test_only, chapters, scenes.
- chapter: story namespace 안의 고유 id, status, required 장면 ID 배열. 배열 순서가 장 진행 순서다.
- scene: namespace 안의 고유 id, chapter, status, requires 선행 장면, choices 선택 ID, when={선행 장면:선택 ID}. when의 출처는 반드시 requires에도 있어야 한다.
- required 장면을 모두 완료하면 다음 장으로 전환한다. 마지막 장 완료로 전체 완료를 투영한다. 장 완료 후에는 그 장의 optional 장면을 실행할 수 없으므로 꼭 필요한 장면은 required 또는 필수 장면의 선행 조건으로 선언한다.
- 자기참조/순환/미존재 참조/미래 장면 선행 조건/서로 모순되는 필수 선택은 등록 거부. 모든 선택 경로의 완주 가능성은 작성자가 별도 테스트해야 한다. 특정 선택이 필수 장면을 잠그는 의도치 않은 막힘은 스키마만으로 완전히 탐지하지 못한다.

```gdscript
var adapter = preload("res://story/story_progress_content.gd").new(definition)
var metadata = adapter.definition()
# 실제 정본 출처로 교체; 기본 출처는 P6 시스템 계약만 가리킨다.
metadata.canon_sources = approved_sources
var bound = Binding.build([metadata], {definition.id: adapter}, "single")
if not bound.accepted: return
bound.runtime.enable_module(definition.id)
```

기존 Registry가 콘텐츠 namespace/타입/참조를 검증하고 Binding이 Runtime에 모듈을 등록한다. 차단 장면은 공개 Registry symbols에 추가하지 않는다. 승인 장면이 차단된 장/선행 장면을 참조하면 Registry가 거부하므로 필요한 승인 경계를 먼저 정리한다. 새 Registry, Manager, Autoload는 만들지 않는다.

## 실행·권한·상태

서버가 인증한 actor와 현재 요청 life, 서버가 검증한 완료 원인에서만 `adapter.submit(runtime,world,actor,life,request_id,scene_id,choice_id)`를 호출한다. 이 메서드 자체가 NPC 거리·증거·퀘스트 완료를 증명하지 않는다. 기존 물리/대화/조사 어댑터에서 도메인 조건 확인 후 고정된 scene ID를 연결한다. 임의 scene ID를 받는 production RPC는 금지한다.

- Runtime이 상태 소유: 모듈 → people → actor → life → schema2 events.
- 클라이언트 변이 금지, 비활성/이전 생애/다른 사람 생애 요청 거부.
- Runtime의 모듈별 request receipt와 Director의 장면별 완료 검사로 재시도/중복을 차단.
- progress는 현재 actor/life의 복사본만 반환. 인증된 peer→actor 매핑은 호출자가 책임진다.
- Runtime 원본 snapshot은 모든 사람의 상태를 담으므로 클라이언트 전송 금지.
- 비활성화는 상태를 유지하며 조회/변이를 막는다. 재활성화 후 재사용한다.

## 저장과 완료 경계

기존 ModuleStore.save/restore로 합성 저장을 검증했다. 복원은 비활성 Runtime에서만 가능하고 모듈 구성/버전/이벤트 순서를 재검증한다. state schema2는 구 person.main_story schema1과 호환되지 않으며 자동 이관하지 않는다. 정의 변경은 version을 올리고 명시적 이관 없이는 저장을 reject_preserve한다. 단순 표현 데이터는 그래프 밖에 두어 표현 교체가 저장 버전을 불필요하게 바꾸지 않도록 한다.

ModuleStore에는 production v23의 백업/복구/동시 writer 기능이 없다. submit 성공 후 save 실패 시 메모리의 진행은 남으며 재시도가 필요하다. 아직 게임 SaveCheckpoint/UI에 연결하지 않았다. 출시 저장 연결 시 P5처럼 후보 세계와 진행을 함께 원자적으로 저장하고 실패 복구·종료·재접속을 검사해야 한다. 현 합성 경로를 production sidecar로 사용하지 않는다.

`StoryCompletionContract.hub_eligibility`는 활성 싱글/현재 생애/실제 콘텐츠 완료를 검증하는 로컬 후보 인터페이스다. test_only 완료로 멀티 해금 불가. 실제 접속 메뉴/허브/서버 신뢰 증명은 후속 구현이며 클라이언트의 eligible 응답을 신뢰하지 않는다. 계승 candidates는 기록/칭호/NPC 반응 범주의 빈 proposal, 실제 데이터 이전 없음.

## 콘텐츠 추가 시 수정 범위와 필수 검사

| 유형 | 필요한 변경 | 불필요한 변경 |
|---|---|---|
| 장/장면 추가 | 정의 데이터, 승인 출처, 해당 fixture/테스트 | Core, Director, Contract |
| 게임 이벤트 연결 | 기존 콘텐츠 어댑터의 서버 검증 후 submit 연결, 명시적 조립 목록 | 새 Event Bus/Manager |
| 표현 교체 | 별도 대사/라벨/아트 데이터 | 저장된 scene ID |
| 실제 저장/멀티 허브 | 별도 안전한 연결 작업과 실패/인증 검증 | 기존 Chapter I/P5 상태의 강제 병합 |

필수 검사: 유효/잘못된 ID·순환·필수 조건·선택 일치/불일치·장 전환·최종 완료·placeholder 거부·중복·다른 생애/사람·클라이언트 권한·비활성 보존·정의 버전 불일치·저장 복원·실제 ENet. 새 모듈을 추가해 기존 Core 파일 diff=0도 확인한다.

실행 (저장소의 `worktrees/core-modular-architecture` 기준):
```sh
env GODOT_BIN=/Users/junheejang/Documents/Vestige/.tools/godot/Godot.app/Contents/MacOS/Godot python3 scripts/verify_rules.py
python3 scripts/run_story_progress_enet.py --godot /Users/junheejang/Documents/Vestige/.tools/godot/Godot.app/Contents/MacOS/Godot --logs /tmp/vestige-p6-enet-review
```

ENet fixture는 기존 런타임과 실제 로컬 ENet 전송을 사용하지만 고정된 테스트 토큰의 별도 프로브다. 실제 게임 RPC 연결, Steam 인증, 사람 플레이 QA 성공을 의미하지 않는다.
