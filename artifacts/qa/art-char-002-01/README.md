# ART-CHAR-002-01 실제 Godot 검증

[검증 보고서](../../../docs/handoffs/chapter1-idle-art-remaster-validation.md).

- `engine-report.json`, `parse-report.json`: 실제 실행/종료 코드/213파일 파싱.
- `p1e-final/`, `p1f-final/`: 이번 후보에서 다시 실행한 전체 회귀와 ENet 증거.
- `alignment-audit.json`: 손·무기32개 정렬 및10개 신규 PNG 알파/여백.
- `transition-measurements.json`: 신체 높이와 실제 전환 프레임19→20 RGB 변화, 원본 아틀라스 무변경 해시.
- `rendered/old-new-npc-directions.png`: 기존/신규 플레이어와 NPC4방향 비교.
- `rendered/equipment-*.png`, `village.png`, `creation-preview.png`: 실제 외형·장비·게임·미리보기.
- `rendered/idle.gif`, `idle-to-walk.gif`: 위쪽 기존/아래쪽 신규,20fps2초, 전환은1초 시점.
- `rendered-sha256.json`:26PNG+11GIF 해시.

Godot4.5.1 Apple M2 OpenGL로 생성했다. 정지/전환은 합성 상태 캡처이며 사람의 수동 플레이가 아니다.
기능 PASS와 최종 아트 승인을 분리한다. 연속 PNG238개는 `rendered/motion/`에 재생성되며 Git에는 GIF를 보관한다.
