# ART-CHAR-002-01 — 플레이어 정지 아트 리마스터 후보
> 2026-12-14 후속: Godot4.5.1 실제 import/렌더링/전체 회귀/ENet 검증 PASS. 최종 아트 승인은 보류하며 정지→보행 외형 차이를 기록했다. [검증 보고서](chapter1-idle-art-remaster-validation.md). 아래 NOT_RUN은 후보 제작 당시 기록이다.

기준 b16dbb1fa75684562e524e0b466806f5b81421ca (CHARACTER-QA-002). 기존 QA-002의 기술 검증은 유지하고, 정지 아트의 개선 후보만 동일 브랜치에 연결한다. 최종 아트 승인 아님.

## 실제 산출물
- 4방향 × 4 idle 슬롯 = 16. 72×72 공통 셀, 288×288 보조 아틀라스 10개(base, cloth, skin, hair0/1/2, cloak, hood, leather, iron). 기존 검/활/effect 아틀라스와 socket을 그대로 사용한다.
- 신체 높이 50–51 source px(기본 머리0 합성 기준), 발 y54, 기준점(36,41), world 표시 36×36, 기존 공격/이동/충돌 변경 없음. 머리 비율을 줄이고 피부/천/가죽/금속의 구분을 위해 수작업 픽셀 영역과 명암을 재설계했다. 1:5–1:6 머리 비율과 NPC와의 최종 시각적 일치는 아직 승인받지 않았다.
- 기존 idle 무기 손잡이 좌표 유지: 정면/후면 (46,37+bob), 우측 (41,37+bob), 좌측 (30,37+bob), bob [0,-1,-1,0]. 명시 좌표는 audit.json 참조. 실제 무기 합성에서 픽셀 오차 <=1px인지 Godot 렌더 확인 필요. 검/활 PNG와 socket 코드는 변경하지 않았다.
- 3가지 헤어, 기존 피부/머리/옷 tint, 갑옷/후드/망토 합성 순서 보존. 레이어 전체를 같은 셀에 정렬했다. 원래 224 슬롯 아틀라스 13개는 변경하지 않고 보존한다.
- character_art.gd texture_for: src가 idle 행 0~3인 경우에만 새 아틀라스를 선택한다. 이 방식은 이미 검증된 나머지 208 슬롯을 건드리지 않는다. 보행·공격으로 전환할 때 새 정지 외형과 기존 동작 외형 사이 차이가 있을 수 있으며, 이번 단계에서는 의도적으로 남겨 두었다. 주요 고정 NPC는 그대로이며 일반 NPC/캐릭터 생성 미리보기는 기존 hero 경로에서 새 idle을 사용한다.

## 정적 검사
- 생성기: python3 scripts/build_idle_remaster.py (Pillow).
- PNG 재디코딩 원본 일치, 이진 알파, 각 레이어 16셀 비어 있지 않음, 셀 경계 2px 이상, 신체 높이 50–51 확인. 원본→Git blob SHA 일치.
- 새 Godot 계약 테스트 test_idle_remaster_art.gd: 10개 새 텍스처와 16 슬롯 route 및 208 non-idle 슬롯 fallback 검사.
- 이번 커밋의 Godot import/파싱/실제 렌더/회귀는 NOT_RUN. QA-002의 1,862 항목을 이번 변경의 PASS로 재사용하지 않는다.

## 다음 QA / 승인
- Codex에서 editor import 및 test_idle_remaster_art, test_dark_pixel_animation, visual_character, run_dark_pixel_validation, P1-E/F 수행.
- 기존 검/활 idle 손잡이, 후드 숨김, 3가지 헤어 및 피부/옷 색, 앞/뒤/옆 갑옷 가림과 그림자 확인.
- 실제 메인 씬에서 기존 NPC와 같은 크기로 정지 외형 비교. 정지→보행 전환 차이를 기록하되 보행·전투 아틀라스는 이번 단계에서 수정하지 않는다.
- 정지 외형 승인 후 ART-CHAR-002-02에서 walk 32 슬롯 및 발 접촉 메타데이터를 신규 비율에 맞춰 제작. 발 미끄러짐은 이번 커밋에서 개선하지 않았다. 전투 타이밍/기존 world 규칙/저장 v23/Core 변경 없음. main 미병합.
