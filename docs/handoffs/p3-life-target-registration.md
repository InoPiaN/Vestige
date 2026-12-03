# P3 생애 권한과 공통 조사 대상 등록
기준2f3a2a6 /1192 PASS. 브랜치 codex/p3-life-target-registration.

## P3-A 사전 영향 분석
현재 command(kind,value)는 요청 당시 life를 전달하지 않고 main이 실행 시 현재 life를 사용한다. 죽은 인물의 지연 요청이 후임 인물 명령으로 해석될 수 있다. Core 변경 없이 main의 기존 peer→actor→현재 person.life 경계에서 검사한다.
command에 선택적 request_life 문자열을 추가한다. 조사 명령만 빈 값/불일치를 거절하고, 다른 command 호출 인자는 유지한다. 새 클라이언트 perform은 조사 시 보이는 자신의 life를 전송한다. 구버전 조사 호출은 fail closed이며 혼합 버전 네트워크 호환을 보장하지 않는다. 서버/클라이언트 동시 갱신 필요. 로컬 inspect_chapter1 호출은 기존 두 인자를 지원한다.
거절 요청은 도메인 호출/저장에 진입하지 않는다. 중복 성공 요청은 기존 증거 소유 검사가 차단한다. 기존 token/peer 매핑을 재사용하며 Steam 인증이나 토큰 탈취 방지를 추가하는 것은 아니다.
P3-B/C는 단계별 구현 및 검증 후 아래에 기록한다. 사용자 저장/스태시/다른 worktree 보존. main 병합/푸시 없음.

P3-A TESTED: 신규11 + 기준1192 =1203 PASS. 실제 ENet 위조 생애/누락 생애/정상 조사/서버 사망·재생성/이전 생애 지연/새 생애 조사/중복/재접속 PASS. test-only subclass가 생애 전환을 제어하며 production RPC에 테스트 명령을 넣지 않았다. 초기 테스트는 속도 제한100ms 안에 요청해 응답 확인에 실패; 테스트 간격만 수정했다. 로그: ../architecture/validation/p3-a/.

## P3-B 공통 조사 대상 (TESTED)
content/inspection_targets.gd는 새 Registry가 아닌 stateless 검증/선택/실행 도우미다. 기존 ContentBinding이 기존 Registry를 결과에 함께 제공하며 targets를 검사한다. 대상 필드: id(기존 조사ID),owner(등록모듈),region,x,y,radius,priority,adapter,source,precondition='adapter'. 위치/거리 유한성, 양수 거리, 중복ID, 소유 모듈과 어댑터 일치 검사. 선행 조건과 최종 권한은 기존 어댑터에 위임하고 candidate는 조회용 preview를 사용한다. 승인 manifest와 대상 정의는 신뢰된 명시적 조립 목록이다.
우선순위는 큰 값 우선, 동률은 target ID 사전순. 비활성/선행 조건 미충족 대상도 E를 소비하여 겹친 다른 행동으로 우회하지 않는다. 기존 조사 우선 정책을 유지하고 legacy 조사 우선순위는100, 일반 시설은 조사 후보가 없을 때 기존 경로를 실행한다. N 기록은 비활성과 무관하게 남는다.
main은 E01 분기를 제거하고 공통 targets lookup으로 실행한다. 미이관된 기존 증거는 EVIDENCE의 명시적 목록으로만 허용하며 알 수 없는 ID는 도메인 호출 전 거절한다. story/chapter1_content_assembly.gd가 명시적 목록을 제공한다. 대상 검증/활성 실패 시 새 Runtime을 shutdown/free한다. Core/저장/RPC 추가 변경 없음.
P3-B 신규23 +1203 =1226 PASS. 중복/잘못된 정의, 우선순위/동률, 대상 중첩과 비활성 차단, 합성 상태 격리, 등록대상 실행/생애/지역/거리, E01/기존 전체 회귀 검증. ../architecture/validation/p3-b/rules.txt. 헤드리스이며 수동 화면 QA 아님.
