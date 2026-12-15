# ART-CHAR-002-01 실제 Godot 검증

[검증 보고서](../../../docs/handoffs/chapter1-idle-art-remaster-validation.md).

- `engine-report.json`, `parse-report.json`: 실제 실행/종료 코드/213파일 파싱.
- `p1e-final/`, `p1f-final/`: 이번 후보에서 다시 실행한 전체 회귀와 ENet 증거.
- `alignment-audit.json`: 손·무기32개 정렬 및10개 신규 PNG 알파/여백.
- `transition-measurements.json`에 신체 높이, [정지 원본](rendered/motion/idle-to-walk-19.png)과 [보행 원본](rendered/motion/idle-to-walk-20.png) 사이의 RGB 변화, 기존 아틀라스 해시를 기록했다.
- `rendered/old-new-npc-directions.png`: 기존/신규 플레이어와 NPC4방향 비교.
- `rendered/equipment-*.png`, `village.png`, `creation-preview.png`: 실제 외형·장비·게임·미리보기.
- `rendered/idle.gif`와 `rendered/idle-to-walk.gif`는 위쪽에 기존 아트, 아래쪽에 신규 아트를 보여 준다. 각 40장 중 연속된 동일 화면을 합쳐 5프레임과 19프레임으로 저장했다. 재생 시간은 각각 2초이며 보행은 1초에 시작한다.
- `rendered-sha256.json`:26PNG+11GIF 해시.

Godot4.5.1 Apple M2 OpenGL로 생성했다. 정지/전환은 합성 상태 캡처이며 사람의 수동 플레이가 아니다.
기능 PASS와 최종 아트 승인을 분리한다. 연속 PNG 238개는 `rendered/motion/`에 재생성되며 측정 원본 2장을 Git에 추가로 보관했다.
