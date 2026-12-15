# ART-CHAR-002-02 보행 리마스터 검증

2026-12-15 · `art/chapter1-placeholder-assets` · 기준 `a51215b872fa41f7a5730fcf560057519526d906`

**기능 검증 완료. 최종 아트 승인 보류.** 4방향 32개 보행 자세가 모두 표시됐다. 정지에서 보행으로 넘어갈 때 바뀌는 픽셀은 네 방향 합계 3,102개에서 1,757개로 43.4% 줄었다. 지지발은 0.25초 동안 상하 7, 좌우 3 world px 움직였다. 특히 측면에서 발이 앞으로 밀린 뒤 다음 자세에서 되돌아온다.

[이전·신규 32슬롯](../../artifacts/qa/art-char-002-02/rendered/walk-comparison.png) · [보행 GIF](../../artifacts/qa/art-char-002-02/walk-comparison.gif) · [정지와 보행 GIF](../../artifacts/qa/art-char-002-02/idle-walk-idle.gif) · [90도 전환](../../artifacts/qa/art-char-002-02/turn.gif) · [잿빛 마을 이동](../../artifacts/qa/art-char-002-02/village.gif) · [게임 전체 화면](../../artifacts/qa/art-char-002-02/rendered/village-walking.png)

## 실행 결과

macOS, Apple M2, Godot 4.5.1.stable.official.f62fdbde1, Compatibility OpenGL 4.1 Metal. 메인 씬과 HUD를 실행하고 실제 키 입력 경로에 합성 이벤트를 주입했다. 저장은 임시 fixture만 사용했다. 사람의 조작감 평가는 별도로 남는다.

| 검사 | 결과 | 근거 |
|---|---|---|
| 에디터 import 및 개별 GDScript 파싱 | PASS | 216/216, import 오류 없음 |
| test_walk_remaster_art.gd | PASS | 1,241개 통과 표시. 12개 텍스처, 셀, 여백, 손과 발, 강화 위치, 기존 소켓 검사 |
| test_idle_remaster_art.gd | PASS | 219개 통과 표시 |
| test_dark_pixel_animation.gd, test_chapter1_placeholder_character_art.gd | PASS | 각각 실패 목록 비어 있음 |
| test_character_motion_refinement.gd | PASS | 47개 통과 표시 |
| visual_character.gd | PASS | 실제 픽셀 검사 47개 |
| capture_walk_remaster.gd | PASS | 저장 확인 포함 935개 통과 표시, 실패 0. 직진 260표본, 방향 전환 구간 68표본, 정지 확인 |
| P1-E | PASS | 9/9. 기존 규칙 72개 스크립트, 3,079개 통과 표시, 실패 0. 제1장 통합 8종 재실행 포함 |
| P1-F ENet | PASS | 서버와 두 클라이언트, 재접속. 증거·추론 유지, 타인 기록 비공개, 대화 UI 미승계. 패킷·스크립트 오류 없음 |
| 화면 분석·GIF 인코딩 | PASS | 32개 고유 자세, 검·활 그립 64개, 검 +3 효과 32개, 지지 구간 16개. GIF 4개 재디코딩 |

[실행 명령과 결과](../../artifacts/qa/art-char-002-02/engine-report.json) · [개별 파싱](../../artifacts/qa/art-char-002-02/parse-report.json) · [P1-E](../../artifacts/qa/art-char-002-02/p1e-final/existing_game_rules.log) · [ENet](../../artifacts/qa/art-char-002-02/p1f-final/p1f-report.json). 엔진 실행 10항목 모두 PASS. 같은 테스트의 재실행과 화면 저장 확인이 포함되어 통과 표시 수는 합산하지 않았다. 이동·충돌, 채집·제작, 장비·전투, 대화, 조사·증거·수첩·일지, 건물, 저장 호환성을 포함한다. 저장 호환성 로그의 월드 저장 실패는 잘못된 증거 순서를 넣고 기존 파일 보호를 확인한 테스트 60행의 의도된 출력이다. ENet 서버 종료 코드 -15는 클라이언트 검사 후 테스트 도구의 종료 처리다.

## 정지와 보행 전환

ART-CHAR-002-01에서 사용한 1280×960 SubViewport, 2배 nearest, 기본 외형과 의복, 철검 +0을 유지했다. 20fps로 0.95초 idle2와 1.00초 walk0의 각 72×72 셀에서 RGB 중 하나 이상이 달라진 픽셀을 한 번씩 셌다. 셀 기준점은 (36,41)이다. 이전 검증의 idle-to-walk-19/20 아래 행과 이번 비교 위 행이 네 방향 모두 픽셀 단위로 일치했다. 양쪽은 같은 신규 정지 아트를 쓰고 위 행만 이전 보행을 사용한다. 복귀는 1.95초 walk7과 2.00초 idle2를 비교했다. 이 두 경계는 자세 비교용으로 고정했으며 실제 키 해제 후 정지는 마을에서 따로 검사했다.

| 방향 | 시작 기존 → 신규 (px) | 감소율 | 복귀 기존 → 신규 (px) |
|---|---:|---:|---:|
| 정면 ↓ | 855 → 366 | 57.2% | 856 → 304 |
| 좌측 ← | 708 → 510 | 28.0% | 738 → 468 |
| 후면 ↑ | 855 → 371 | 56.6% | 856 → 332 |
| 우측 → | 684 → 510 | 25.4% | 723 → 472 |

머리와 몸통의 크기가 정지와 가까워졌다. 측면은 다리를 크게 벌리는 0·4번 자세와 검을 든 팔의 각도 변화가 여전히 눈에 띈다. 픽셀 감소율만으로 자연스러움을 판정하지 않았다.

## 마을에서 측정한 발의 이동

실제 `main.tscn`에서 (18.5,10) 타일을 출발점으로 WASD 방향별로 독립 실행했다. 속도 3.2타일/초, 타일당 16 world px, 기존 거리 위상과 충돌 판정을 유지했다. 첫 이동은 1/128초, 이후 1/64초 간격으로 65장씩 기록했다. 한 지지 구간은 16간격, 본체 이동 12.8 world px이다. 0→4와 4→0에서 각각 같은 발을 끝까지 추적했다.

메타데이터는 추적할 발과 독립 렌더의 밑창 견본을 고르는 데 썼다. 고정된 960×640 마을 화면에서 본체 주변을 검색해 7×3 RGB 견본이 정확히 한 번 일치할 때만 좌표를 채택했다. 밑창 아래쪽 중앙의 시작·끝 거리와 표본 간 거리 합을 각각 2로 나눴다. 260장에 구간 경계의 두 발을 함께 기록해 CSV는 272행이다. 밝기·가림이 다른 장소에는 같은 일치 검사를 그대로 적용하기 어렵다.

| 방향 | 첫 구간 밑창 화면 좌표 (px) | 순이동 실측 4회 (world px) | 누적 경로 실측 4회 (world px) | 설계상 순이동 |
|---|---|---|---|---:|
| 정면 | (587,339) → (587,353) | 7, 7, 7, 7 | 11, 13, 13, 13 | 6.8 |
| 좌측 | (584,333) → (578,333) | 3, 3, 3, 3 | 15, 17, 17, 17 | 2.8 |
| 후면 | (587,327) → (587,313) | 7, 7, 7, 7 | 11, 13, 13, 13 | 6.8 |
| 우측 | (599,333) → (605,333) | 3, 3, 3, 3 | 15, 17, 17, 17 | 2.8 |

설계값은 12.8에서 아트의 발 이동 폭 6 또는 10을 뺀 값이다. 이번 표본에서는 본체가 정수 픽셀로 반올림되어 각 구간에서 화면상 13 world px 이동했다. 측면 첫 구간에서 3→4틱 사이 발은 진행 반대로 2 world px 돌아왔다. 따라서 끝점만 보면 중간 흔들림을 놓친다. 이 경로 길이는 표본 간격과 시작 위상에 의존한다.

[접촉 좌표 CSV](../../artifacts/qa/art-char-002-02/contacts.csv) · [수치 요약](../../artifacts/qa/art-char-002-02/measurements.json) · [월드 좌표와 위상](../../artifacts/qa/art-char-002-02/rendered/ground.json). 한 행이 한 지지 구간이고 각 열은 4틱 간격인 고정 배경 연속 사진은 [정면](../../artifacts/qa/art-char-002-02/support-down.png), [좌측](../../artifacts/qa/art-char-002-02/support-left.png), [후면](../../artifacts/qa/art-char-002-02/support-up.png), [우측](../../artifacts/qa/art-char-002-02/support-right.png)에 있다.

## 동작과 장비 판독

- 우→하→좌→상으로 각 17틱씩 1/32초 간격으로 진행했다. 방향 변경 때 거리 누적량이 틱당 0.25씩 이어지고 걷기가 유지됐다. 정지 시 기존 motion 타이머를 거쳐 idle로 돌아갔다. 자동 달리기는 꺼져 있다. 직각 전환에서 실루엣이 즉시 바뀌어 발 방향이 한 번에 꺾여 보인다.
- 측면 1·2와 5·6에서 무릎 굽힘과 발목 들림이 보이지만 다리가 교차할 때 양쪽 부츠 구분이 짧게 약해진다. 정면과 후면은 지지 다리의 길이 변화가 크고 골반 회전이 작아 계단을 오르내리는 인상이 남는다. 머리 크기는 안정적이며 팔은 다리와 반대로 흔들린다.
- [정면](../../artifacts/qa/art-char-002-02/rendered/gear-walk-down.png) · [좌측](../../artifacts/qa/art-char-002-02/rendered/gear-walk-left.png) · [후면](../../artifacts/qa/art-char-002-02/rendered/gear-walk-up.png) · [우측](../../artifacts/qa/art-char-002-02/rendered/gear-walk-right.png). 각 방향 맨손, 검, 활, 검 +3, 가죽, 철, 철+후드+망토, 후드 숨김 8행이다. 손 위치에 그립 색이 나타났고 +3 입자는 프레임별 소켓과 시간 오프셋을 적용한 2×2 위치와 일치했다. 몸에서 분리되는 갑옷이나 후드 잔상은 보이지 않았다. 후면은 망토가 철갑을 덮는다. 측면에서 팔과 검, 후면에서 활과 허리가 겹쳐 손 모양이 잘 읽히지 않는다.
- 다음 제작에서는 발목·무릎의 중간 자세, 지지 구간별 밑창 이동 간격, 상하 원근과 골반의 체중 이동, 무기와 손의 앞뒤 관계를 우선 다듬는다. 달리기 전환이나 속도 보정, 임시 효과는 적용하지 않았다.

## 검사 중 수정 및 재현

최초 캡처는 첫 이동 후의 화면을 0틱으로 세어 51회 위상 불일치가 발생했다. 한 틱을 먼저 진행하면 네 번째 표본이 정확히 슬롯 경계에 걸렸다. 반 틱부터 촬영해 모든 슬롯의 같은 위상을 비교했고 기대 프레임 검사를 유지했다. 별도 파싱 도중 이전 캡처 실패가 집계에 남아 최종 import와 전체 파싱을 다시 실행해 종료 코드 0을 확인했다. 두 번째 촬영에서 (15.5,10) 출발 후 위쪽 47틱에 기존 ‘E · 조사’ 문구가 부츠를 가려 탐색이 실패했다. 안내 UI를 유지하고 시작점을 옮겨 네 방향을 모두 다시 측정했다. 조사 지점에서 캐릭터를 가리는 기존 UI 배치는 후속 검토 대상이다.

수정 범위는 실행기, 보행 캡처와 수치 분석 코드, 결과물 및 문서다. 실제 보행 렌더러에서 새로운 기술적 오류는 재현되지 않았다. 정지 16개, 보행 후보 32개, 나머지 176개 슬롯과 Core·저장·전투·스토리를 그대로 유지했다.

저장소 루트에서 실제 화면을 사용할 수 있는 Godot과 Pillow가 설치된 Python으로 실행한다. 이전 검증 PNG 19·20은 그대로 둔다. 중간 PNG는 실행 시 다시 만들며 저장소에는 전환 원본 4장과 요약 자료를 남긴다.

```bash
GODOT_BIN=/Users/junheejang/Documents/Vestige/.tools/godot/Godot.app/Contents/MacOS/Godot
python3 scripts/run_dark_pixel_validation.py --godot "$GODOT_BIN" --walk-remaster --output artifacts/qa/art-char-002-02
/Users/junheejang/Documents/Vestige/.venv-asset/bin/python scripts/measure_walk_remaster.py
```
