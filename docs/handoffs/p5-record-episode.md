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
