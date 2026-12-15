# ART-CHAR-002-03 검 공격 리마스터 검증

2026-12-15 · `art/chapter1-placeholder-assets` · 대상 `bb92d98829f0c415022d0f9317553fea1664ec40` · 비교 `60e32b1554b527b3cada54c06e2a90de932f88fa`

**기능 검증 완료. ART-CHAR-002-04 활 공격 리마스터 진행 가능. 검 공격 최종 아트 승인은 보류한다.** 실제 마을에서 4방향 모두 피해가 반영된 첫 화면에 검 타격 궤적이 나타났다. 마지막 자세가 idle0과 일치해 복귀는 개선됐다. 측면에서 곧바로 타격 자세로 넘어가는 변화와 후면 손 가림은 추가 검토가 필요하다.

[전체 제작 자세 비교](../../artifacts/qa/art-char-002-03/rendered/melee-comparison.png) · [실제 재생 순서만 비교](../../artifacts/qa/art-char-002-03/attack-only.gif) · [마을 검 공격](../../artifacts/qa/art-char-002-03/village-iron_sword.gif) · [마을 맨손](../../artifacts/qa/art-char-002-03/village-none.gif) · [마을 활](../../artifacts/qa/art-char-002-03/village-shortbow.gif)

## 첫 실행 실패와 수정

최초 import와 파싱은 통과했지만 신규 테스트에서 슬롯 7과 idle0의 레이어 바이트 비교 8건이 실패했다. 이 검사를 포함한 P1-E도 8/9로 실패했다. [첫 실행 집계](../../artifacts/qa/art-char-002-03/first-run-engine.json)와 [실패 원문](../../artifacts/qa/art-char-002-03/first-run-melee.log)을 남겼다. 집계의 일반 로그 경로에는 재실행 결과가 있다.

- 원본 RGBA는 동일했다. Godot이 가져온 텍스처를 비교하니 셀 y=70~71에서 hair2 92픽셀, hood 120픽셀의 RGB가 달랐다. 212픽셀 모두 양쪽 알파가 0이었다. 정지 첫 행 아래에는 다른 머리와 후드가 있고 검 공격의 마지막 행 아래에는 다음 셀이 없다. Godot의 투명 경계색 보정이 서로 다른 이웃 색을 채웠다.
- `idle_remaster`와 `melee_remaster`의 `hair2.png.import`, `hood.png.import` 네 파일에 `process/fix_alpha_border=false`를 지정했다. 원본 PNG, nearest 필터, 기존 바이트 비교 조건은 유지했다. 재import 후 4방향 11개 레이어의 최종 자세 일치 검사가 통과했다. 02B에 보존된 정지·장비 화면과도 RGB 차이가 없었다.
- `desktop/tests/capture_melee_remaster.gd`에 마을 공격 12건, 강화 단계·외형, 보행 복귀와 비교용 위상 캡처를 추가했다. `scripts/measure_melee_remaster.py`로 PNG, 상태 기록, 기존 화면을 검증하고 GIF와 CSV를 생성했다. 게임 런타임 코드, Core·저장·이동·충돌·전투·스토리 및 기존 아트 원본은 수정하지 않았다.

## 실제 판정과 첫 화면

격리한 메인 씬에서 늑대와의 거리를 한 타일로 맞추고 방향별로 초기 월드를 복원했다. 목표를 향하지 않는 상태에서 `game.perform("attack")`을 한 번 호출했다. 피해 확인과 첫 렌더 사이에는 월드 시간을 진행하지 않았다. 이후 62.5ms 간격으로 500ms까지 관찰했다.

| 무기 | 네 방향의 적 HP | 첫 자세 | 첫 화면 검증 | 피해와 표시의 시뮬레이션 시차 |
|---|---|---|---|---:|
| 철검 +0 | 50 → 28 | melee 2 | 정면·후면 궤적 69px, 좌·우 70px | 0ms |
| 맨손 | 50 → 41 | melee 2 | 검·타격 궤적 0px | 0ms |
| 단궁 | 50 → 34 | ranged 5 | 투사체 28px, shot_time 0.2초 | 0ms |

- 제작 슬롯은 4×8=32개다. 0·1은 제작용 준비 자세로 유지했다. 0.5초 검과 맨손 공격은 모두 `[2,3,4,5,6,7,7,7]`로 진행해 실제 고유 검 자세는 4×6=24개였다. 2~4에만 검 궤적이 있고 관찰 구간에서 추가 피해는 없었다. 마을 검·맨손 각 32표본의 캐릭터 전경을 장비별 렌더와 대조했다.
- 활은 처음부터 발사 자세를 선택했고 0~187.5ms 표본에서 투사체가 보였다. 250ms부터는 사라졌고 추가 피해는 없었다. 활의 0.7초 동작 중 이번 마을 연속 촬영은 첫 0.5초다. 전체 자세는 별도 시트로 비교했다.
- 0ms는 게임 상태와 첫 렌더가 같은 시뮬레이션 시점을 사용했다는 뜻이다. 장치 입력에서 모니터 표시까지의 지연이나 ENet 왕복 지연은 측정하지 않았다. 마을의 원형 표시와 붉은 영역은 기존 대상 및 적 경고 표시다.

[시점 요약](../../artifacts/qa/art-char-002-03/contact-summary.csv) · [108개 상태 기록](../../artifacts/qa/art-char-002-03/rendered/contacts.json) · [검 연속 사진](../../artifacts/qa/art-char-002-03/timeline-iron_sword.png) · [맨손](../../artifacts/qa/art-char-002-03/timeline-none.png) · [활](../../artifacts/qa/art-char-002-03/timeline-shortbow.png). 연속 사진은 위에서부터 정면·좌측·후면·우측, 왼쪽부터 명령 전과 0~500ms의 9장이다. 마을 GIF는 같은 순서로 2×2 배치했다.

## 전환 비교

02B 렌더러 사본은 비교 커밋과 일치한다. 기본 외형·철검 +0, 2배 nearest, 기준점 (36,41)의 72×72 셀에서 RGB가 달라진 픽셀을 한 번씩 셌다. 정지 4개와 보행 32개 위상을 네 방향에서 동일한 가중치로 비교했다. 진입은 슬롯 2, 복귀는 슬롯 7을 사용했다.

| 전환 | 02B 평균 px | 03 평균 px | 변화 |
|---|---:|---:|---:|
| 정지 → 검 | 953.50 | 1,041.69 | +9.25% |
| 보행 → 검 | 991.97 | 1,009.56 | +1.77% |
| 검 → 정지 | 875.25 | 168.69 | −80.73% |
| 검 → 보행 | 921.27 | 542.17 | −41.15% |

| 방향 | 02B 슬롯 7 → idle0 | 03 → idle0 | 03 → idle1 | 03 → idle2 | 03 → idle3 |
|---|---:|---:|---:|---:|---:|
| 정면 | 939 | 0 | 398 | 397 | 0 |
| 좌측 | 800 | 0 | 306 | 306 | 0 |
| 후면 | 939 | 0 | 357 | 357 | 0 |
| 우측 | 791 | 0 | 289 | 289 | 0 |

정지에서 측면 공격으로 넘어갈 때 좌측 평균은 892→1,087.5px, 우측은 885.5→1,088.5px였다. 정면은 1,031.5→984.25px였다. 변경량에는 타격 궤적과 자세 변화도 포함된다. 정지 복귀 시점의 호흡 위상에 따라 차이가 남는다. 마을의 500ms 표본에서는 idle1으로 복귀했다.

[144개 위상별 원자료](../../artifacts/qa/art-char-002-03/transitions.csv) · [방향별 평균](../../artifacts/qa/art-char-002-03/measurements.json) · [정지 진입과 복귀](../../artifacts/qa/art-char-002-03/idle-melee.gif) · [보행 진입](../../artifacts/qa/art-char-002-03/walk-melee.gif) · [공격 후 보행 복귀](../../artifacts/qa/art-char-002-03/resume-melee.gif). 비교 GIF 위는 02B, 아래는 03이다. 40fps 비교와 16fps 마을 GIF에서 같은 이미지가 반복되는 시간은 GIF의 프레임 유지 시간에 포함된다.

## 장비와 시각 판독

- [정면](../../artifacts/qa/art-char-002-03/rendered/gear-melee-down.png) · [좌측](../../artifacts/qa/art-char-002-03/rendered/gear-melee-left.png) · [후면](../../artifacts/qa/art-char-002-03/rendered/gear-melee-up.png) · [우측](../../artifacts/qa/art-char-002-03/rendered/gear-melee-right.png). 행 0~7은 맨손, 철검, 철검 +3, 가죽, 철갑, 철갑+망토+후드, 같은 조합의 철검 +3, 후드 숨김이다. 장비 변경 픽셀은 각 레이어 범위 안에 있었다.
- [강화 단계·외형](../../artifacts/qa/art-char-002-03/rendered/variants-left.png)과 방향별 `variants-*.png`는 위에서부터 +0~+3, 피부·머리 모양·머리색·의복색 변경이다. 32자세에서 네 단계가 구별됐고 손잡이·검 끝의 지정 픽셀과 +3 입자 위치 오차는 각각 0px였다. +0~+2에는 해당 입자가 없었다. [좌표표](../../artifacts/qa/art-char-002-03/equipment.csv)의 입자 오차 기준은 시계와 월드 반올림을 반영한 2×2 예상 위치다. 정적 소켓부터 입자 좌상단까지의 실제 간격은 표본에서 최대 6.325 화면 px였다.
- 2·3번의 넓은 하체 지지는 읽힌다. 회수 때 양발이 함께 좁아져 한 발로 무게를 받는 느낌은 약하다. 골반과 어깨가 기울지만 측면에서 첫 타격 자세로 한 번에 크게 바뀐다. 어깨·팔꿈치·손목이 분리돼 보이는 프레임은 발견하지 못했다. 후면 망토가 팔을 덮은 채 검이 앞으로 그려져 손이 검을 감싸는 모습은 불명확하다. 손잡이 픽셀 일치는 관절의 자연스러움을 보증하지 않는다.
- 후속 작업은 측면 진입 실루엣, 복귀 시 지지발과 골반, 망토와 손의 앞뒤 관계를 우선한다. 공격 준비 0·1을 삽입해 피해 시점을 바꾸지 않는다. 활 리마스터도 기존 발사 슬롯 5와 투사체 시점을 회귀 기준으로 삼는다.

## 실행 환경과 최종 검사

macOS Apple M2, Godot 4.5.1.stable.official.f62fdbde1, OpenGL 4.1 Metal Compatibility. 실제 화면을 렌더링한 자동 검사이며 사람의 조작감 평가는 남는다. 사용자 저장은 사용하지 않았다.

| 검사 | 최종 결과 |
|---|---|
| 에디터 import / 개별 파싱 | PASS · 검 공격 텍스처 12개, GDScript 223/223 |
| test_melee_remaster_art | PASS · 5,422개 통과 표시 |
| test_idle_remaster_art / test_walk_remaster_art / test_character_motion_refinement | PASS · 219 / 4,602 / 51개 통과 표시 |
| test_dark_pixel_animation / test_chapter1_placeholder_character_art | PASS · 실패 목록 비어 있음 |
| visual_character / capture_melee_remaster | PASS · 47 / 683개 통과 표시, 저장 확인 포함 |
| 비검 공격 RGB | PASS · 논리 192셀과 보행 중간 96셀을 11개 화면으로 대조. 이전 커밋의 비검 공격 8장과 장비 4장도 RGB 일치 |
| P1-E | PASS · 9/9, 기존 규칙 73개 스크립트 11,866개 통과 표시, 실패 0 |
| P1-F ENet | PASS · 기본·관찰 클라이언트 및 재접속, 패킷·스크립트 오류 없음 |
| PNG 수치 분석 / GIF 재디코딩 | PASS · 마을 공격 12회, GIF 7개 |

[최종 실행 11항목](../../artifacts/qa/art-char-002-03/engine-report.json) · [개별 파싱](../../artifacts/qa/art-char-002-03/parse-report.json) · [렌더 로그](../../artifacts/qa/art-char-002-03/capture.log) · [P1-E](../../artifacts/qa/art-char-002-03/p1e-final/p1e-report.json) · [ENet](../../artifacts/qa/art-char-002-03/p1f-final/p1f-report.json). 중복 실행과 저장 확인이 있어 통과 표시를 합산하지 않았다. 호환성 테스트의 잘못된 저장 거부 로그와 ENet 검사 종료 시 서버 정리 코드 -15를 확인했다.

저장소 루트에서 다음 명령으로 재현한다. 중간 PNG는 실행 시 다시 생성한다. 마을 공격 첫 화면 12장과 전 시점의 무손실 비교표를 저장소에 포함했다.

```bash
GODOT_BIN=/Users/junheejang/Documents/Vestige/.tools/godot/Godot.app/Contents/MacOS/Godot
python3 scripts/run_dark_pixel_validation.py --godot "$GODOT_BIN" --melee-remaster --output artifacts/qa/art-char-002-03
/Users/junheejang/Documents/Vestige/.venv-asset/bin/python scripts/measure_melee_remaster.py
```
