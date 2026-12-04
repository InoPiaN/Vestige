# P5 기록 보존·빈집 에피소드
기준31424c0, 사용자 P4 QA 종료 보고 수신. 실제 최신 자동 기준1332(요청의1320에 표시수정12추가). codex/p5-record-preservation. 사용자 저장/다른 작업트리/스태시 보호, push/main 병합 없음.

## 단계
A 공통 기록 aggregate·합성 저장 / B 실제 월드 저장 경계 / C 에피소드 상태 / D 입력·화면·권한 / E 회귀·ENet / F 화면·수동QA 준비 / G 인계·임시데이터 manifest. 각 단계 별도 커밋.

## A 검증 완료
record_rules + 기존 InteractionContent 기반 record_content. 원본/사본 참조, 최초/현재 위치, 작성·발급·소유·보관자, 허가, 이동/관찰, actor/life 개인진행을 하나의 상태로 원자 갱신한다. trusted 세션·생애·거리·입회와 revision으로 재전달/경쟁 요청을 거절. 미확정 인물은 null. 공개 투영은 허용 필드만 반환.
기존 ModuleRuntime/ModuleStore 사용, Core 변경0. 합성32신규/전체1364 PASS. 저장 staging 실패 후 이전 완전상태 복원, 재시도 뒤 새 완전상태 복원, 손상파일 덮어쓰기 차단 확인. 초기 테스트의 JSON 숫자 int/float 비교 문제는 양쪽 JSON 정규화 비교로 수정했다. 손상fixture 파싱 오류 출력은 예상된 거절이며 성공으로 숨기지 않는다.
실게임 저장/ENet 연결은 아직 이 단계 범위 밖. 세션 발급·입회 존재 확인은 호출하는 권한 계층의 책임이며 클라이언트가 trusted_session을 제출할 수 없다. 원본·이력·진행이 함께 저장되지만 ModuleStore에 backup/fsync/다중 프로세스 writer가 추가된 것은 아니다.

## B 구현·관련 검증 완료
기존 v23 파일 안의 선택적 record_archive(schema1)에 공통 원장과 boolean 진행 플래그를 함께 저장한다. 과거 설계의 sidecar/bundle 후보 대신 기존 WorldStore staging/backup 경로를 재사용하기로 결정: 이번 사용자의 기존 저장 재사용·일관 저장 구현 승인이 근거다. v23 전체 교체/자동 사용자 저장 이관 없음. 없는 필드는 그대로 유효, 알 수 없는 schema/비정상 필드는 거절. 구버전 실행본의 새 필드 의미 검증은 보장하지 않으므로 새 진행을 구버전에서 플레이하지 않는다.
후보 world 복사본 저장 성공 후에만 메모리 원장 적용. 실패하면 행동 미적용 안내, 재시도는 같은 요청으로 다시 검증. revision CAS와 기존 단일 authority 이벤트 루프로 경쟁 요청 하나만 승인한다. 다중 서버 writer는 지원하지 않는다. 네트워크 snapshot에서 전체 원장을 제거하고 본인 생애의 허용 투영만 전달한다.
관련11검사 PASS: 실제 staging 실패/복원·기존 backup·타인비공개·생애·미래schema. backup은 load checkpoint에 의해 갱신될 수 있어 저장된 실제 backup 전체와 비교한다. Core 변경0. 에피소드 아직 미연결.

## C 구현·관련 검증 완료
사용자가 provisional 기술 ID/요약 안내/임시 위치·추상 허가 주체 연결을 명시 승인했다. record_episode_data는 표현/좌표, record_episode는 상태 전환을 분리한다. 정본 증거 ID 추가 없음. 임시 집17,4는 World.walkable 확인. 실제 내부방 신규 건설이 아니라 허가 확인 뒤 조사하는 장소 프록시다. 보고/공유 플래그 독립, 회상은 transient 결과에만 사용 예정. 허가 문서 원본/사본과 탁본은 별도 실물. 이관은 원본 하나만 이동. 관련27검사 PASS. 생애별 첫 관찰, 공유는 보고 후에도 선택 가능, 다른 사람이 먼저 이관하면 현 보관 확인으로 진행하는 기술 정책을 적용한다. 관계/책임/결말 사실로 확대하지 않는다.

## D 입력·화면·기존 초안 연결
사용자 정정에 따라 ad81304의 인물집/지식트리/관계 장면/폭풍 장면을 git show로 확인. 초기 후보B/C·날 선 말 중심 초기안·E01로 상세 회상 해금·허가 전 원본을 들고 보여주는 연출·제작자/손상 원인 추측은 제외. 승인 결정과 부합하는 기존22개 대사/행동 발췌만 JSON에 정확한 원문으로 보존했다. 행마다 source/revision/line/decisions/status=draft/canon_status=approved_premise_only. 원문 없는 단계는 짧은 진행 안내. 최초 의뢰에서 탁본을 미리 언급하지 않는다. 관찰의 공식/수첩 기록 위치(AD)는 미확정이므로 새 E항목/손상 문구 저장 없이 관찰 완료 플래그만 유지.
등록 목록에 provisional.storm_records 하나 추가. 기존 Runtime/Binding 수명, main 세션·모달·버튼·E/T/N, PixelWorld 공통 marker 재사용. NPC T→자료 보존 의뢰 버튼, 빈집 E, N에 다음 행동. 새 전역Manager/Core 수정 없음. 기존 E NPC 대화 fallback은 유지.
서버는 peer→actor/life→token/expiry/location/choice/revision/활성generation 검증 후 후보 world를 저장하고 원장을 적용한다. UI에 transient draft만 보내며 snapshot 원장은 제거. 이동·재접속·비활성화/재활성화는 입회 세션을 무효화. 새 RPC는 기존 RPC를 교체하지 않는다. 미확정 행위자/기관명·명칭을 자동 생성하지 않는다.
관련UI18검사 PASS. 최초 일반 NPC 대화는 기존 방문 이벤트를 생성하므로 그 직후를 기준으로 P5 회상 비기록을 비교한다. 이전 '전체 events 무조건 빈 값' 가정은 기존 기능을 삭제하는 대신 테스트 기준을 수정했다.

## E 검증 완료 범위
최종 전체1423 PASS = 최신 P4 1332 + P5 91. 신규 세부: record_preservation32, record_world_store11, record_episode28, record_episode_ui19, 기존 presentation의 새 장소1. 기존1320도 포함한다. 전체 FAILURES []. UI의 기존 방문 이벤트 기준 수정 후 최종 전체를 재실행했다. 추가로 창 닫기 시 transient 입회 token 해제/서버 end RPC를 보강했다.
실제 ENet: 별도 서버와 두 클라이언트, 현재 actor/life 세션, 동시 중복 이관 1회 적용, 관찰자 비공개, 서버 프로세스 종료·재시작 후 재접속, 새 생애의 지연 요청 거절 PASS. fixture 전용 위치 이동은 실제 사람의 보행으로 간주하지 않는다. 기존 제1장 ENet도 별도 결과로 보존한다.
권한 호출은 한 서버 프로세스 main thread에서 직렬 처리한다. 두 서버가 같은 저장을 동시에 쓰는 운영은 지원하지 않는다. 파일 flush/rename·기존 backup 계약 이상 fsync/전원 장애 보장을 새로 주장하지 않는다.

## F 실제 화면·수동 QA 준비 완료
최종 macOS Godot4.5.1 OpenGL 화면4장 촬영 후 직접 확인. 지도상의 임시 빈집17,4, NPC T 진입, 의뢰 초안·E 조사 패널·물리 관찰 화면이 표시됨. 실제 World.move의 기존 경로와17,4 접근도 자동 검사했다. 화면 캡처는 위치를 지정하는 합성 실행이며 사람의 플레이 PASS가 아니다. MANUAL_QA_P5.md에 새 임시 저장 실행,11단계,분기/재실행/비활성/기존 조사 회귀 절차를 작성했다. P5 사람 QA는 NOT_RUN.

## G 인계·보존
커밋 A dadb48d / B bf6d538 / C 9da1543 / D 95667c5 / E 691020d / F c05177b / G 이 문서 포함 커밋. PLACEHOLDER_MANIFEST.md에 안정적 기술 ID, 현재 표현, 승인/draft상태, 교체 대상, 파일, 저장 영향을 기록했다. source22행 검증과 화면자료를 함께 보존.
Core 변경파일0. 신규 콘텐츠 추가는 story의 데이터/상태/대사와 명시적 assembly 등록을 중심으로 한다. 이번은 새 저장 도메인/입력 유형 최초 연결이므로 main.gd의 세션/화면/투영과 world_store.gd의 optional validator에 변경이 필요했다. 같은 에피소드 데이터의 문구/명칭/아트 교체에는 권한/저장 로직 변경이 필요 없다. 전혀 다른 콘텐츠 유형의 무수정 자동 연결까지 완성됐다고 주장하지 않는다.
원격 백업 후보는 codex/p5-record-preservation 전체 이력(최신P4+P5-A~G)이다. 원격 origin/main 비교는 cached0647798 기준이며 이번 fetch/push/PR/main 병합은 하지 않았다. 승인 후 원격 최신SHA와 중복 커밋을 재검토하고 해당 feature만 백업한다. 루트 .venv-asset, 다른 작업트리 미커밋, 기존stash를 건드리지 않았다.
잔여: 사람 P5 QA, 실제로 걷는 빈집 내부 맵/최종 건물 아트·연출, 공식 명칭·허가 인증 양식·자료 상세·대사 최종 승인. DEC-02AD 이후 관찰 기록 위치, 손상 원인/정확한 형태·시점·행위자, 이렌 최후, 메인ACT I 연결은 보류. 원본 이관은 검증된 의뢰 액션으로 즉시 수행하는 provisional 표현이며 물리 운반/가방 슬롯 기능은 아니다. 기존E/T 겸용대화는 유지.
