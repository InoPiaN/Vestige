# ART-CHAR-002-02B — 보행 정밀 개선
기준 59ee8bba7cd3db20fd7e530ba79e9e1d7beb3f9e. 002-02 검증 아트/보고서 그대로 보존. 최종 아트 승인 아님.
## 제작 및 통합
- 기존 4방향×8 logical walk 슬롯 유지. 각 슬롯 사이3개 중간 자세 추가: 4방향×32 표시 자세=128, 신규 중간 자세96. 12개 1152×864 PNG, 각 72×72, 기존 global row4..11, x+288×subframe. 정지16 및 기타176 원본 변경 없음. 224 logical 슬롯 유지.
- 주기 내 지지발 선형 후퇴, 스윙발 smoothstep 및 무릎 굽힘/발목 lift, 작은 골반 좌우 하중 이동, 앞뒤 다리 겹침 순서, 팔 counter-swing. 머리/의복/장비 공통 모델 유지. 발/손/그립/검끝/입자 좌표 128개 자세마다 명시. 손 앞뒤 가림은 기존 합성 계약 유지하며 최종 자연스러움은 별도 검증.
- visual_state의 기존 walk frame/거리 위상/공격 타이밍은 그대로. visual dictionary에 walk_subframe만 추가. 별도 입력, 속도, collider, 저장, RPC, Core, NPC AI 없음. render_source로 세부 소스 선택; 직접 지정한 key pose는 subframe0 기본. 검 강화 socket도 동일 세부 자세 선택. 기존 run 기본 비활성 유지.
- 이전 idle 및 walk 생성기 재생성 PNG 전체 RGBA 픽셀 동일 확인. 이전 아트와 새 후보는 별도 경로. 테스트 전용 002-02 renderer fixture로 비교하며 런타임에서 미참조.
## 정적 검사 및 모델
- 128 자세, 방향별32 고유 기본 합성. 12 PNG 디코딩/이진 alpha/셀 여백>=2/그립256개 및 발 alpha256개 확인. Git blob SHA 일치. 변경량의 기준은 source RGBA/무기 제외, 기존 Godot RGB 수치와 직접 비교 금지.
- 한 세부 위상당 이동0.8 world px, 반주기12.8. 측면 지지발 24 source px, 상하16 source px 상대 이동 설계. 이론 잔차0.8/4.8 world px. 기존 정수 root 반올림과 동일 반틱 샘플을 근사한 모델은 측면 순이동1, 누적5~6, 상하 순이동5, 누적8 world px. 실제 밑창 렌더 추적 수치 아님. 특히 상하 길이 원근, 측면 교차 occlusion, 피부와 무기의 앞뒤 가림은 남을 수 있다. 90도 전환 전용 프레임은 추가하지 않음.
- Godot import/파싱/실제 렌더 및 P1-E/F 이번 커밋에서 NOT_RUN. 기존 PASS 재사용 금지.
## QA
`python3 scripts/run_dark_pixel_validation.py --godot /absolute/path/to/Godot --walk-refinement --output artifacts/qa/art-char-002-02b`
`python3 scripts/measure_walk_refinement.py`
새 capture_walk_refinement.gd: 02 기준 fixture와 새 아트 비교, 4 subpose 그룹×4 방향 장비 비교, 기존 260개 실제 마을 표본과 같은 조건, trace에 subframe 추가. 측정 도구는 02 기준 전환값(366/510/371/510 및 복귀304/468/332/472)을 먼저 확인하고 같은 밑창 탐색을 사용. 만약 교차나 가림으로 RGB template가 유일하지 않으면 실패로 기록하고 좌표/표본 근거 유지하며 추적기를 개선할 것. 새 측정의 목표 측면 순<=3 누적<=10, 상하 순<=5 누적<=8 world px. 수치 통과와 수동 시각 품질은 별도. 기존 02 증거/스크립트는 기준 커밋에서 재현. 02B 보고서는 docs/handoffs/chapter1-walk-refinement-validation.md. main 미병합.
