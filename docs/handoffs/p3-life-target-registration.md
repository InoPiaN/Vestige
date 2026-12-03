# P3 생애 권한과 공통 조사 대상 등록
기준2f3a2a6 /1192 PASS. 브랜치 codex/p3-life-target-registration.

## P3-A 사전 영향 분석
현재 command(kind,value)는 요청 당시 life를 전달하지 않고 main이 실행 시 현재 life를 사용한다. 죽은 인물의 지연 요청이 후임 인물 명령으로 해석될 수 있다. Core 변경 없이 main의 기존 peer→actor→현재 person.life 경계에서 검사한다.
command에 선택적 request_life 문자열을 추가한다. 조사 명령만 빈 값/불일치를 거절하고, 다른 command 호출 인자는 유지한다. 새 클라이언트 perform은 조사 시 보이는 자신의 life를 전송한다. 구버전 조사 호출은 fail closed이며 혼합 버전 네트워크 호환을 보장하지 않는다. 서버/클라이언트 동시 갱신 필요. 로컬 inspect_chapter1 호출은 기존 두 인자를 지원한다.
거절 요청은 도메인 호출/저장에 진입하지 않는다. 중복 성공 요청은 기존 증거 소유 검사가 차단한다. 기존 token/peer 매핑을 재사용하며 Steam 인증이나 토큰 탈취 방지를 추가하는 것은 아니다.
P3-B/C는 단계별 구현 및 검증 후 아래에 기록한다. 사용자 저장/스태시/다른 worktree 보존. main 병합/푸시 없음.

P3-A TESTED: 신규11 + 기준1192 =1203 PASS. 실제 ENet 위조 생애/누락 생애/정상 조사/서버 사망·재생성/이전 생애 지연/새 생애 조사/중복/재접속 PASS. test-only subclass가 생애 전환을 제어하며 production RPC에 테스트 명령을 넣지 않았다. 초기 테스트는 속도 제한100ms 안에 요청해 응답 확인에 실패; 테스트 간격만 수정했다. 로그: ../architecture/validation/p3-a/.
