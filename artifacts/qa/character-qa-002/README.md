# CHARACTER-QA-002

실제 Godot 4.5.1 / Apple M2 OpenGL 렌더링과 격리 fixture 검사 결과.
[인계 및 교체 규격](../../../docs/handoffs/chapter1-character-motion-refinement.md).

- `engine-report.json`: 명령, 종료 코드, 로그, 최종 PASS/FAIL.
- `parse-report.json`: 210개 GDScript.
- `p1e-final/`: 전체70개 규칙 스크립트(1,619 PASS)와 제1장 재검사.
- `p1f-final/`: 실제 ENet 서버, 두 클라이언트, 재접속.
- `measurements.json`: 80개 발 실루엣, 위상 전환, 보폭·타격 시점 계산. 픽셀 발 접촉 고정 검사가 아니라 한계를 포함한 측정이다.
- `rendered/`: 정지25 PNG,20fps GIF9개. `world-*`는 실제 월드 규칙 실행, 나머지 동작 GIF는 합성 타이머 비교.
- `before/`: QA-001에서 보존한 Godot GIF. `world-walk`와 자세별 `melee`/`ranged`를 전후 비교에 사용한다.
- `rendered-sha256.json`: 최종 렌더 산출물 해시.

과거 QA-001 world 전투 fixture에는 장비 수량 누락 문제가 있었다. 과거 `world-shortbow`는
단궁 공격 증거로 사용하지 않는다. 이번 capture.log는 실제 장비 유지, 검HP100→78/frame2,
활HP100→84/frame5/shot0.2를 검사한다. 테스트 성공을 전문 아트 승인이나 사람 플레이로 해석하지 않는다.

재현 명령은 인계 문서 참조. 연속 PNG는 `rendered/motion/`에 재생성하며 Git에는 대응 GIF를 보관한다.
