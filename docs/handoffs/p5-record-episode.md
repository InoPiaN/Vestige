# P5 기록 보존·빈집 에피소드
기준31424c0, 사용자 P4 QA 종료 보고 수신. 실제 최신 자동 기준1332(요청의1320에 표시수정12추가). codex/p5-record-preservation. 사용자 저장/다른 작업트리/스태시 보호, push/main 병합 없음.

## 단계
A 공통 기록 aggregate·합성 저장 / B 실제 월드 저장 경계 / C 에피소드 상태 / D 입력·화면·권한 / E 회귀·ENet / F 화면·수동QA 준비 / G 인계·임시데이터 manifest. 각 단계 별도 커밋.

## A 검증 완료
record_rules + 기존 InteractionContent 기반 record_content. 원본/사본 참조, 최초/현재 위치, 작성·발급·소유·보관자, 허가, 이동/관찰, actor/life 개인진행을 하나의 상태로 원자 갱신한다. trusted 세션·생애·거리·입회와 revision으로 재전달/경쟁 요청을 거절. 미확정 인물은 null. 공개 투영은 허용 필드만 반환.
기존 ModuleRuntime/ModuleStore 사용, Core 변경0. 합성32신규/전체1364 PASS. 저장 staging 실패 후 이전 완전상태 복원, 재시도 뒤 새 완전상태 복원, 손상파일 덮어쓰기 차단 확인. 초기 테스트의 JSON 숫자 int/float 비교 문제는 양쪽 JSON 정규화 비교로 수정했다. 손상fixture 파싱 오류 출력은 예상된 거절이며 성공으로 숨기지 않는다.
실게임 저장/ENet 연결은 아직 이 단계 범위 밖. 세션 발급·입회 존재 확인은 호출하는 권한 계층의 책임이며 클라이언트가 trusted_session을 제출할 수 없다. 원본·이력·진행이 함께 저장되지만 ModuleStore에 backup/fsync/다중 프로세스 writer가 추가된 것은 아니다.
