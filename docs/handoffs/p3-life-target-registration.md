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

## P3-C E05 연결 (TESTED)
기존 diary adapter의 공통 부분을 story/chapter1_evidence_content.gd로 매개변수화했다. E01 wrapper는 기존 ID/API를 유지한다. chapter1_content_assembly의 명시적 CONTENT 목록에 chapter1.chapel / chapel_traces / E05 행을 추가했다. 조사 내용·좌표·출처·거리·늑대 선행 조건·증거/이벤트 쓰기는 기존 Investigation/Interaction에서 재사용한다. 새 증거 ID/장면/결말 없음.
P3-B 커밋4387222 이후 main.gd, desktop/core, desktop/content 변경0. 실행 파일 변경은 story 공통 어댑터 추가, E01 wrapper 축소, 조립 목록 확장뿐이다. 이후 이미 구현된 동종 증거 추가는 조립 목록 행과 테스트가 필요하다. 새 종류의 도메인 행동은 기존 InteractionContent를 상속하는 어댑터가 필요하며 임의 자동 탐색/로딩은 하지 않는다.
E01/E05는 Runtime 모듈 활성 상태를 따로 갖지만 실제 증거는 같은 사람의 기존 story.evidence에서 ID별로 보존한다. 타 생애는 별도 person으로 생성된다. Registry나 Core 상태에 복사하지 않는다. 저장 v23/타인 snapshot 정책 유지.
검증: 신규16 +1226 =1242 PASS. 전체 신규50 = P3-A11 + P3-B23 + P3-C16. 기준1192에는 P2의44가 이미 포함되어 다시 더하지 않는다. 늑대 차단/해제 후 legacy 상태·메시지 동등성, E05 논리 ID, 중복·비활성 보존·E01 독립 활성, v23 복원, E/N 표시, 일반 대장간 상호작용 통과. 최초 테스트는 브란 NPC 좌표를 대장간 좌표로 사용하여 실패했으나 시설 정의 World.PLACES를 읽도록 수정했다. 게임 위치/시설은 바꾸지 않았다.
실제 ENet: 위조/누락 생애, 정상/후임 조사, 서버 사망·새 생애 후 지연 요청 거절, 중복, E01/E05 서버 실행, 같은 생애 재접속 모두 PASS. 별도 기존 two-client ENet의 개인 정보 비공개/대화 세션/재구성/재접속도 PASS. 서버 -15는 테스트 runner의 정리 종료다. P3-C 로그는 ../architecture/validation/p3-c/.

## 최종 경계·남은 문제
Core 및 원본 조사/대화/WorldStore 수정0. main RPC와 composition은 기능 연결 계층의 변경이다. 네트워크 command 인자 추가로 새 서버/클라이언트를 함께 사용해야 한다. 기존 일반 명령의 life 검증 확대는 이번 범위 밖이다. 기존 token 기반 인증을 Steam/계정 인증으로 강화한 것은 아니다.
대상 조립은 신뢰된 프로그램 코드다. source는 추적용 메타데이터이며 사실 기록은 기존 어댑터가 쓴다. 선행 조건은 domain adapter가 실행 시 재검증하며 preview의 허용 여부를 서버 증거로 사용하지 않는다. 비활성 대상은 E를 소비하고 N은 과거 기록을 계속 보여준다.
권한 실패 응답은 저장하지 않으며 timestamp를 포함한 world를 건드리지 않는다. 성공·중복 domain 경로의 기존 checkpoint 동작은 유지한다. 중복 기록은 증거 ID 소유 검사로 방지하며 모든 범용 명령의 replay journal을 추가한 것은 아니다.
수동 플레이/화면 QA, 릴리스 빌드, 문서 브랜치 병합, main 병합/원격 push 미실행. 사용자 저장·기존 worktree·스태시 보존. 다음은 다른 기존 조사 대상의 단계적 등록과 비활성 안내 UX, 필요 시 일반 명령의 생애별 권한 확대다. 미확정 스토리는 계속 보류한다.
