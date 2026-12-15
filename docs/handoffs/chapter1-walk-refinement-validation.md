# ART-CHAR-002-02B 보행 정밀 개선 검증

2026-12-15 · `art/chapter1-placeholder-assets` · 검증 대상 `97acb675b5299bd5b5f782d8429823c863210fd9` · 비교 `59ee8bba7cd3db20fd7e530ba79e9e1d7beb3f9e`

**기능과 접지 목표 모두 통과. 검·활 공격 리마스터 진행 가능. 보행 최종 아트 승인은 보류한다.** 이동 중 발의 역방향 흔들림이 작아졌고 비보행 192슬롯의 화면은 유지됐다. 반면 이번 정지 복귀 표본에서는 정면과 후면의 상체가 더 크게 바뀐다. 02B를 다음 제작의 임시 기준으로 쓰고, 공격 제작 시 보행에서 공격으로 이어지는 손 위치와 앞뒤 가림을 함께 확인한다. 정지 복귀는 별도 보행 보완 항목으로 남긴다.

[실제 마을 4방향 32자세 느린 재생](../../artifacts/qa/art-char-002-02b/ground-cycle-4x-slow.gif) · [이전/신규 보행](../../artifacts/qa/art-char-002-02b/walk-comparison.gif) · [정지와 보행](../../artifacts/qa/art-char-002-02b/idle-walk-idle.gif) · [직각 전환](../../artifacts/qa/art-char-002-02b/turn.gif) · [마을 이동](../../artifacts/qa/art-char-002-02b/village.gif) · [전체 화면](../../artifacts/qa/art-char-002-02b/rendered/village-walking.png)

## 실제 마을 접지

단위는 반걸음(0.25초)당 world px이다. 이전과 신규 모두 마을 화면에서 추적한 값이다. 신규 열의 4개 값은 같은 방향에서 연속한 네 지지 구간을 뜻한다.

| 지표 | 이전 02 | 신규 02B 실측 | 목표 | 결과 |
|---|---:|---:|---:|---|
| 좌·우 각각 순이동 | 3 | 1, 1, 1, 1 | ≤3 | PASS |
| 좌·우 각각 누적 이동 | 15~17 | 5, 6, 6, 5 | ≤10 | PASS |
| 상·하 각각 순이동 | 7 | 5, 5, 5, 5 | ≤5 | PASS |
| 상·하 각각 누적 이동 | 11~13 | 8, 8, 8, 8 | ≤8 | PASS |

- Godot 메인 씬에서 합성 WASD 입력을 실제 물리 처리 경로로 전달했다. 각 방향 (18.5, 10) 타일에서 첫 1/128초 이후 1/64초 간격으로 65장씩 촬영했다. 이전 기록과 방향·틱·월드 x/y·steps·논리 프레임이 260/260 일치했다. 타일당 16 world px, 초당 3.2타일, 지지 구간당 본체 12.8 world px이다.
- 고정 960×640 뷰포트에서 7×3 RGB 밑창 견본을 검색했다. 메타데이터는 지지발과 독립 장비 화면의 견본을 고를 때 사용했다. 마을 화면에서 정확히 한 곳에 일치한 좌표를 사용해 시작·종료 거리와 연속 위치 간 거리 합을 각각 2로 나눴다. 260장, 양발을 기록한 경계 포함 272점, 실패 0, 제외 0. 최초와 최종 실행 모두 추적에 성공했다.
- 첫 지지 구간의 화면 좌표는 정면 (587,341)→(587,351), 좌측 (582,333)→(580,333), 후면 (587,325)→(587,315), 우측 (601,333)→(603,333)이다. [전체 좌표](../../artifacts/qa/art-char-002-02b/contacts.csv) · [월드 기록](../../artifacts/qa/art-char-002-02b/rendered/ground.json) · [수치 요약](../../artifacts/qa/art-char-002-02b/measurements.json)
- 제작상 순이동 잔차는 측면 0.8, 상하 4.8이다. 정수 좌표 반올림을 포함한 모델의 예상값과 이번 실측이 일치했다. 상하 두 지표는 목표 상한에 있다. 다른 샘플 간격, 이동 시작 위상, 대각선이나 네트워크 지연까지 같은 수치를 보장하지 않는다.
- 좌우 각 방향에서 네 구간의 64개 간격 중 역방향 이동은 전후 모두 12회였다. 진행축으로 부호를 붙여 계산하면 최대 되돌림은 3→1, 되돌림 합은 27→9 world px로 줄었다. 되돌림 자체는 남는다.

고정 배경 연속 사진은 [정면](../../artifacts/qa/art-char-002-02b/support-down.png), [좌측](../../artifacts/qa/art-char-002-02b/support-left.png), [후면](../../artifacts/qa/art-char-002-02b/support-up.png), [우측](../../artifacts/qa/art-char-002-02b/support-right.png)에 있다. 각 행은 한 지지 구간이며 열 간격은 4틱이다. 느린 재생은 4방향을 이 순서로 배치하고 첫 주기 32장을 3배 nearest 확대해 16fps로 재생한다. 20fps 비교 GIF와 [기본 자세 비교표](../../artifacts/qa/art-char-002-02b/rendered/walk-comparison.png)는 위 행이 02, 아래가 02B다.

## 전환과 시각 품질

기본 외형, 철검 +0, nearest 2배, 72×72 셀에서 RGB가 다른 픽셀을 세었다. 이전 검증의 전환 PNG 4장과 이번 비교 위 행의 16셀은 모두 동일했다. 시작은 0.95초 idle2→1.00초 walk0이고 복귀는 1.95초 walk7→2.00초 idle2다. 신규 복귀 직전의 세부 위상은 30(7번 슬롯, 중간 자세 2)이다.

| 방향 | 시작 02 → 02B (px) | 복귀 02 → 02B (px) |
|---|---:|---:|
| 정면 | 366 → 389 | 304 → 683 |
| 좌측 | 510 → 538 | 468 → 553 |
| 후면 | 371 → 393 | 332 → 660 |
| 우측 | 510 → 540 | 472 → 547 |

- 정지 외형의 색과 기본 비율은 유지된다. 복귀 시 정면 셀의 위 41행에서 바뀐 픽셀은 134→473, 후면은 125→437이다. 아래 31행은 각각 170→210, 207→223이다. 증가분이 머리·몸통·팔과 장비가 있는 윗부분에 몰린다. JSON의 세 구역은 y=0~16, 17~40, 41~71이다. 이 수치는 지정한 두 자세 사이의 차이다. 키를 놓는 모든 경우를 대표하지 않는다.
- 측면에서 발을 회수할 때 무릎과 발목이 작은 간격으로 움직여 8자세 때의 큰 도약이 줄었다. 교차 순간의 부츠 경계는 여전히 짧게 겹친다. 상하 방향은 다리가 길어졌다 짧아지는 인상이 강하다. 골반 좌우 이동이 작아서 지지발로 무게가 넘어가는 느낌은 제한적이다.
- 우→하→좌→상 17틱씩 이동했다. 68틱 모두 방향과 steps 증가, 세부 위상이 맞고 해제 후 idle로 돌아왔다. 전용 회전 자세가 없어 직각 전환 순간 발끝은 바로 꺾인다.
- [정면](../../artifacts/qa/art-char-002-02b/rendered/gear-walk-down-1.png) · [좌측](../../artifacts/qa/art-char-002-02b/rendered/gear-walk-left-2.png) · [후면](../../artifacts/qa/art-char-002-02b/rendered/gear-walk-up-3.png) · [우측](../../artifacts/qa/art-char-002-02b/rendered/gear-walk-right-2.png). 16장에 128자세 × 8조합을 렌더링했다. 검·활 그립 256개와 검 +3 효과 128개가 지정된 위치와 맞았다. 검·활·가죽·철·망토·후드 변경 768쌍에서 각 장비의 불투명 영역 밖에 변경 픽셀이 없었다. 후면 망토가 철갑을 덮고 후드 숨김도 작동한다. 측면 검과 팔, 후면 활과 허리의 겹침 때문에 손가락이 무기를 감싸는 모양은 구분하기 어렵다.
- 후속 아트 작업에서는 복귀 직전 상체 높이, 앞뒤 다리의 원근, 골반 하중 이동과 손의 가림을 우선 점검한다. 검·활은 기존 즉시 판정과 발사 시점을 유지한 채 접촉 자세와 보행 사이의 연결을 비교한다.

## 기술 검사와 재검증

macOS Apple M2, Godot 4.5.1.stable.official.f62fdbde1, OpenGL 4.1 Metal Compatibility. 실제 렌더러로 촬영했고 임시 저장 경로만 사용했다. 검증은 스크립트 입력과 렌더 관찰로 진행했다.

| 검사 | 최종 결과 | 확인 내용 |
|---|---|---|
| PNG import / 전체 GDScript | PASS | 신규 12개 텍스처, 219/219 파싱 |
| test_dark_pixel_animation / test_chapter1_placeholder_character_art | PASS | 논리 224슬롯, 양쪽 실패 목록 비어 있음 |
| test_walk_remaster_art | PASS | 4,602개 통과 표시. 32개 키 자세와 중간 96개, 셀·레이어·그립·소켓 |
| test_idle_remaster_art / test_character_motion_refinement | PASS | 각각 219 / 47개 통과 표시. 자동 달리기 비활성, 공격 시점 유지 |
| visual_character / capture_walk_refinement | PASS | 47 / 1,295개 통과 표시. 캡처 저장 확인 포함 |
| 실제 RGB 측정 | PASS | 방향별 고유 자세 32개. 정지 16 및 기타 176슬롯의 8개 비교표가 기존 RGB와 일치 |
| P1-E | PASS | 9/9. 기존 규칙 72개 스크립트, 통과 표시 6,440개, 실패 0. 제1장 8종 재실행 |
| P1-F | PASS | 서버, 기본·관찰 클라이언트, 재접속. 기록 소유권·증거·추론 유지, 대화 UI 미승계. 패킷·스크립트 오류 없음 |

[엔진 실행 10항목](../../artifacts/qa/art-char-002-02b/engine-report.json) · [전체 파싱](../../artifacts/qa/art-char-002-02b/parse-report.json) · [최종 캡처](../../artifacts/qa/art-char-002-02b/capture.log) · [기존 규칙](../../artifacts/qa/art-char-002-02b/p1e-final/existing_game_rules.log) · [ENet](../../artifacts/qa/art-char-002-02b/p1f-final/p1f-report.json). 통과 표시에는 중복 실행이 있어 합산하지 않았다. 저장 호환성 검사에서 손상된 입력을 거부하는 의도된 오류가 기록됐다. ENet 서버는 클라이언트 검사 뒤 도구에서 종료했다.

첫 실행은 별도 1초 이동 검사에서 FAIL이었다. [당시 화면](../../artifacts/qa/art-char-002-02b/first-run-modal.png)과 [실패 로그](../../artifacts/qa/art-char-002-02b/first-run-capture.log)를 보존했다. 의뢰창이 열린 동안 싱글 플레이 물리 처리가 멈췄다. 창을 연 입력의 출처는 확인되지 않았다. 두 캡처 스크립트에서 이동 검사 동안만 게임 노드의 미처리 키 단축키를 분리했다. 기존 WASD 폴링, 월드 물리 처리와 최종 위치 검사는 유지하고 20틱 각각의 좌표·창 상태와 68틱의 회전 위상 검사를 추가했다. 전체 명령을 다시 실행해 통과했다. 단축키 기능은 기존 키보드 모달 회귀에서 별도로 검사했다.

측정 도구에 이전 전환 원본·260개 월드 기록 일치, 32자세 고유성, 장비 경계, 비보행 RGB 보존, 접지 상한 검사와 느린 재생을 추가했다. 실패 시 방향·틱·자세·추적 발을 출력한다. Core, 저장, 이동·충돌, 전투, 스토리, 런타임 아트와 이전 02 증거는 변경하지 않았다.

## 재현

저장소 루트에서 실행한다. 시스템 Python에 Pillow가 없어 측정에는 기존 가상환경을 사용했다. 중간 PNG는 첫 명령으로 재생성한다. 전환 원본 4장과 주요 화면, GIF 5종, 측정 데이터와 로그를 보존했다.

```bash
GODOT_BIN=/Users/junheejang/Documents/Vestige/.tools/godot/Godot.app/Contents/MacOS/Godot
python3 scripts/run_dark_pixel_validation.py --godot "$GODOT_BIN" --walk-refinement --output artifacts/qa/art-char-002-02b
/Users/junheejang/Documents/Vestige/.venv-asset/bin/python scripts/measure_walk_refinement.py
```
