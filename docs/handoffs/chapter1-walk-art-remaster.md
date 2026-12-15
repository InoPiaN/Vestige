# ART-CHAR-002-02 — 보행 리마스터 후보

기준: 1868a81b033fb898bf51c1b7782ec73097d688a4. 사용자 승인: 신규 정지 후보를 임시 제작 기준으로 사용. 최종 아트 승인과 별개.

## 제작 / 적용
- 4방향 × 8프레임 = 32개 보행 슬롯. 같은 정지 제작 모델을 재사용하고 각 프레임의 다리/팔 자세, 지지발 전환, 무기 그립을 별도 작성했다. 정지 16슬롯은 원본 유지, walk 32만 변경, 나머지 176슬롯은 이전 검증 아트로 fallback. run 기본 비활성 유지.
- 72×72 공통 셀, 288×864 아틀라스 12개(base, cloth, skin, hair0/1/2, cloak, hood, leather, iron, sword, bow). 첫 4행 투명 예약, 기존 global row4..11로 직접 샘플링. 기존 effect는 공유(보행에 미표시). 월드36×36, 기준점(36,41), 기존 tint/장비/레이어 순서 유지.
- 각 발 기준 좌표와 planted/primary_support, 양손, 검 grip/tip/effect socket, 활 양끝 위치를 audit.json에 32개 기록. 발 메타데이터는 제작/검수용이며 실제 충돌 좌표 또는 IK로 사용하는 것이 아니다. 신규 검 강화 입자는 walk_sockets.gd의 명시 좌표를 사용, 다른 상태는 원래 Sockets.SWORD 유지.
- scripts/build_idle_remaster.py: main guard와 optional gait 입력 추가. 기존 정지 10 PNG 재생성 결과는 기존 파일과 RGBA 픽셀 완전 일치(실행 검사). scripts/build_walk_remaster.py는 동일 신체를 가져와 보행 자세를 만들며 Pillow 사용.
- 기존 공격/전투/이동 속도, 거리 위상, 저장 v23, Core, NPC AI, 스토리 수정 없음. 원래 아틀라스와 이전 QA 증거 유지.

## 정적 검사와 한계
- PNG 12개 디코딩 RGBA 일치, 이진 알파, 32셀 비어 있지 않음, 각 셀 최소2px 여백, 첫4행 투명, Git SHA 확인. 기본 신체 합성은 네 방향 각각8개 고유 자세.
- 소스 검사: 손/검 및 활 grip 각각 32개(총64) 지정 픽셀 오차 0px, 발 기준점 64개 base alpha 존재, 검 효과 socket alpha 확인. 이는 실제 손의 해부학적 잡기나 접지 자연스러움까지 확인했다는 뜻 아님.
- 동일 거리 위상은 3.2 world px/slot, 반주기 12.8 world px. 옆모습 지지발 상대 이동 설계폭20 source px =10 world px, 이론 잔차2.8 world px. 상하 방향은 다리 비례를 보호하기 위해 12 source px=6 world px, 이론 잔차6.8 world px. 이전 보고서의 옆모습 추정 8.8px와 비교 가능하나 이번 값은 실제 게임 측정이 아닌 제작 메타데이터 계산이다. 프레임 사이의 미끄러짐, 90도 전환, 정지 전환, 무기·망토 가림, 상하 원근은 실제 GIF에서 추가 확인 필요.
- 정지2→보행0의 머리3종 PNG는 RGBA 완전 일치. 기본 외형/무기 제외 소스 합성 변화량 down369/left457/up369/right457 px. 이전 Godot RGB 수치와 조건이 달라 직접 비교 또는 개선률 계산 금지. 같은 실제 Godot 테스트 조건으로 다시 측정해야 함. 전투 전환 외형 차이는 여전히 남는다.
- 기존 idle route 테스트는 walk에 대한 기대값만 실제 신규 계약으로 갱신, idle/기타 상태 검사는 유지. 신규 test_walk_remaster_art.gd는 실제 import된 PNG, route, padding, grip, foot alpha, 신규/기존 socket 검증. Godot 미실행, 이전 QA PASS는 이번 결과가 아님.

## Codex 인계
1. Godot 4.5.1 import/전체 파싱, 신규 walk 및 idle 테스트, visual_character, 전체 P1-E/F.
2. 기존 QA-002 및 ART-CHAR-002-01와 동일한 실제 Godot 비교 조건: 기존/신규 4방향 idle2→walk0, walk→idle, 8프레임 전후 및 방향 전환. 기존 baseline을 덮어쓰지 말 것. 측정 시 RGB/무기/배율/시간 조건 동일.
3. 실제 입력과 월드 규칙으로 이동하면서 지지발 지면 상대 이동, 부츠/무릎/팔·무기 접합, 장비 가림, 검 +3 위치를 확인. source foot label과 실제 시각 접지는 별도로 판단. 자동 달리기 비활성 유지. 발 미끄러짐을 숨기기 위한 속도/충돌 변경 금지.
4. GIF 및 실제 화면을 artifacts/qa/art-char-002-02에 저장하고 docs/handoffs/chapter1-walk-art-remaster-validation.md 작성. 기존 규칙/저장/Core/main 변경 금지. 기술 오류 수정 후 동일 브랜치 커밋, 최종 아트 승인 별도.
