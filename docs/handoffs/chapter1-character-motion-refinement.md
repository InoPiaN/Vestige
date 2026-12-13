# CHARACTER-QA-002 — 거리 위상·즉시 전투 표현 개선

2026-12-14 · DEC-ART-001 · 기술 구현 및 자동 검증, 아트 최종 승인 별도.

## 기준과 범위

브랜치 `art/chapter1-placeholder-assets`, 작업 전 `0e0409a0fa43ee69dcac0337f16507f40d46b9b2`.
fetch 후 원격 기준 동일, 기존 추적 파일 변경 없음. 기존 별도 작업 트리와 스태시를 보존했다.
작업 후 커밋은 이 문서를 포함하는 동일 브랜치의 CHARACTER-QA-002 커밋이다.
Core, world.gd, 전투 판정/능력치, 저장 v23, RPC, 스토리, NPC AI, 충돌 좌표는 변경하지 않았다.
새 Manager/Autoload 및 새로운 아트 도형은 없다. PNG 13개/224 슬롯은 그대로다.

## 구현

### 보행

`visual_state.gd`는 기존 누적 steps(실제 이동거리 × 2.5)를 그대로 읽는다.
위상은 `steps × 2.0`, 프레임은 `floor(위상) % 8`이다. 프레임 단위 시간 누적이나
새 저장 필드를 도입하지 않았다. 방향 전환에도 동일 거리 위상을 사용하며 충돌로 이동하지 못하면
steps가 증가하지 않는다. 정지하면 기존 idle 중립 발 자세로 돌아온다. 발 접촉을 고정하는 IK는 아니다.

걷기와 비교용 달리기 모두 같은 위상을 사용한다. 이전 `steps × 2.5` 달리기 재계산을 제거했다.
또한 0.55초 후 자동 달리기는 기본 비활성화했다. 속도 변화 없이 보폭/기울기만 커지는 표현은
현재 게임에 적합하지 않다. `sustained_run_preview=true`인 독립 visual tracker에서만 과거 전환을
비교할 수 있다. run 32슬롯은 그대로 유지하며 기존 run 상태 검사도 명시적 opt-in으로 유지한다.

| 정량 항목 | 변경 전 | 변경 후 |
|---|---|---|
| 3.2 단위/초, t=0.55, 거리1.76, steps4.4 | walk0 → run3 | walk0 유지; opt-in run도0 |
| 위상 전환 건너뜀 | 해당 표본에서3슬롯 | 0슬롯 |
| 이동 속도 | 3.2단위/초 | 동일 |
| 걷기 주기 | 2Hz | 동일 |
| 반 주기 이동량 | 12.8 월드 픽셀 | 동일 |
| 현재 옆모습 발 왕복 폭 추정 | 약4 월드 픽셀 | 동일, 아트 미변경 |
| 반 주기 미끄러짐 추정 | 약8.8픽셀 | 남음 |

발 그림에 완전히 맞추는 단순 속도 보정은 6.4Hz 보행을 요구한다. 이 방법은 발 동작이 지나치게
빨라져 채택하지 않았다. 자동 run을 제거한 것은 위상/보폭 불연속의 개선이지 접지 완성 선언이 아니다.
정지/90도 방향 전환 시 서로 다른 발 실루엣 사이 전환도 보간되지 않는다. 더 긴 접지 보폭과
전환용 자세가 필요하다. `measurements.json`의 80개 idle/walk/run 실루엣 최하단 픽셀은
발 위치의 측정 대용값이며, 아티스트가 지정한 좌우 발 접촉점이나 실제 물리 collider는 아니다.

### 검과 활

기존 즉시 피해 계약을 유지한다. melee 시간 슬롯0..7은 기존 원본 `[2,3,4,5,6,7,7,7]`에 대응한다.
준비0/1은 즉시 판정과 모순되므로 런타임 재생 앞부분에서 제외하고 원본에는 보존한다.
원래 effect 레이어가 존재하는 frame2부터 시작해 최초 타격 효과 지연을125ms→0ms로 줄였다.
중복 타격 호출이나 새 권한 타이머는 없다.

활은 원본 frame5(시위에서 화살이 제거된 발사 후 자세)부터 시작한다. 기존 `shot_time` 200ms 동안
5→6→7로 진행하고, 이후 남은 쿨다운 동안7을 유지한다. 빈 공간 공격처럼 projectile이 없는 경우도
기존 attack 시간에서 경과200ms를 계산한다. projectile 종료 시5로 되감기는 현상을 회귀 검사한다.
준비/당김0..4는 유지하지만 즉시 판정 공격 앞에 재생하지 않는다. 당김을 반드시 보여주려면
차후 아티스트가 즉시 발사에 맞는 전용 접촉/회수 프레임을 제공해야 한다.

| 정량 항목 | 변경 전 | 변경 후 |
|---|---|---|
| 피해 발생 | 명령 처리 즉시 | 동일 |
| 검 첫 효과 | 약125ms | 같은 관찰 상태의 첫 렌더 프레임 |
| 활 장전 화살 제거 | 약437.5ms | 첫 렌더 프레임 |
| 기존 projectile 표시 수명 | 200ms | 동일 |

여기서0ms는 시뮬레이션 시간 기준이다. 다음 화면 프레임까지의 렌더 지연과 ENet 전송 지연을
0으로 만들었다는 뜻이 아니다. snapshot이 늦으면 이미 지난 프레임을 생략한다. 피격/회피/방어의
기존 우선순위가 공격을 가릴 수 있으며 이를 임의로 역전하지 않았다.

검 강화 입자는 기존 고정 몸 좌표에서 `weapon_sockets.gd`의 프레임별 검 연결점으로 이동했다.
이는 기존 검 밝은 픽셀의 중심을 추출한224개 source-cell 좌표다. 같은 src와 dst 변환을 사용하여
방향/자세/기울기를 따라간다. 입자 모양/색은 기존 것을 재사용한다. 전문 에셋 교체 때는 밝은 픽셀
추정 대신 명시적인 손잡이·검끝·입자 socket을 제공해야 한다.

## 실제 검증과 증거

Godot `4.5.1.stable.official.f62fdbde1`, macOS26.7.3, Apple M2, OpenGL Compatibility.
실행 파일 `/Users/junheejang/Documents/Vestige/.tools/godot/Godot.app/Contents/MacOS/Godot`.
실제 Main/PixelWorld/생성창/대화창 및 SubViewport를 렌더링했다. 사용자 저장을 사용하지 않고
TestPaths 임시 저장과 기존 P1-E/F 격리 fixture를 사용했다. 자동 입력은 사람의 수동 플레이와 구분한다.

최종 측정 결과와 모든 명령/종료 코드는 [engine-report.json](../../artifacts/qa/character-qa-002/engine-report.json),
[parse-report.json](../../artifacts/qa/character-qa-002/parse-report.json),
[정량 비교](../../artifacts/qa/character-qa-002/measurements.json)에 기록한다.

기존 전체 규칙, 두 아트 검사,47개 실제 픽셀 검사, 새 위상/효과/socket 검사,
실제 이동·전투 캡처와 ENet 서버/두 클라이언트/재접속을 실행한다.
캐릭터 외형/장비/강화/후드 숨김/망토 가림/사망 소멸 검사를 유지했다.
검사 결과의 최종 개수는 아래 실행 결과 표를 기준으로 한다.

| 검사 | 실제 결과 | 개수 |
|---|---|---|
| Godot import / PNG | PASS | 기존 아틀라스 유지 |
| 전체 GDScript 파싱 | PASS | 210파일; 마지막 캡처 수정도 실제 실행으로 확인 |
| 전체 규칙 회귀(P1-E 내부) | PASS | 70 스크립트, 1,619 PASS 항목 |
| 새 motion refinement | PASS | 47항목, 위 1,619에 포함 |
| 기존 두 아트 계약 검사 | PASS | 위 70 스크립트에 포함 |
| 실제 visual_character 픽셀 검사 | PASS | 47항목 |
| 실제 Main/캐릭터 캡처 | PASS | 196항목(183 PNG 저장+13 연결/동작 확인) |
| P1-E | PASS | 9/9, 제1장 재실행8개는 중복 가산하지 않음 |
| 실제 ENet/재접속 | PASS | 서버+primary+observer+reconnect |
| 전문 아트 품질/사람 플레이 | 보류/미실행 | 자동 검사로 대체하지 않음 |

중복 제외 실행 스크립트72개(규칙70+픽셀1+캡처1), 별도 ENet 시나리오1묶음이다.
출력된 PASS/캡처 항목 합계1,862=1,619+47+196이며 파싱210개는 별도 집계한다.
기존 아트 검사 내부 반복은 PASS 라벨을 출력하지 않아 항목 합계에 억지로 더하지 않았다.

캡처 하네스의 이전 장비 fixture 오류도 수정했다. 개별 ID만 넣고 소지 수량을 맞추지 않아
단궁이 정규화 과정에서 해제됐다. 따라서 QA-001의 `world-shortbow.gif`는 실제 단궁 공격 증거로
인정하지 않는다. 이번에는 수량, `gear-` ID, 장비 종류를 맞추고 공격 후에도 실제 착용 종류를 검사한다.
최종 로그에서 검은 HP100→78/frame2/attack0.5, 활은 HP100→84/frame5/attack0.7/shot0.2를 확인한다.

수정 전후 비교:

- [보행 전](../../artifacts/qa/character-qa-002/before/world-walk.gif) / [후](../../artifacts/qa/character-qa-002/rendered/world-walk.gif)
- [검 자세 전](../../artifacts/qa/character-qa-002/before/melee.gif) / [후](../../artifacts/qa/character-qa-002/rendered/melee.gif)
- [활 자세 전](../../artifacts/qa/character-qa-002/before/ranged.gif) / [후](../../artifacts/qa/character-qa-002/rendered/ranged.gif)
- [실제 검 전투](../../artifacts/qa/character-qa-002/rendered/world-iron_sword.gif) / [실제 활 전투](../../artifacts/qa/character-qa-002/rendered/world-shortbow.gif)

전후 자세 GIF는 동일 원본 슬롯을 Godot로 그린 합성 타이머 비교이며 실제 전투 GIF와 구분한다.
과거 world 검 fixture도 무기 정규화 문제가 있었으므로 실제 장비 피해 비교에는 이번 로그만 사용한다.

재현:

```sh
python3 scripts/run_dark_pixel_validation.py --godot /absolute/path/to/Godot --output artifacts/qa/character-qa-002
python3 scripts/package_dark_pixel_evidence.py --output artifacts/qa/character-qa-002
python3 scripts/measure_character_motion.py
# 동일 검 PNG에서 socket 재추출(아트 제작 아님)
python3 scripts/measure_character_motion.py --write-sockets
```

## 에셋 교체 공통 규격

아래는 교체 시 납품/검수 계약이며, 아직 추가 메타데이터 loader를 구현했다는 뜻은 아니다.

| 항목 | 요구 |
|---|---|
| 셀/방향 | 72×72, 288×4032 PNG, 열 down/left/up/right. 상태 시작 행0/4/12/20/28/36/40/46/50, 프레임4/8/8/8/8/4/6/4/6 유지 |
| 표시 크기 | 모든 방향36×36 월드 표시, 기본2배 viewport. 방향별 임의 크기 확대/비등방 축소 금지 |
| 신체 높이 | 성인 중립 머리끝→신발 약48~52 source px를 목표. NPC와 플레이어의 동일 성인 비율 승인 필요. 머리/신체1:5~1:6을 제작 목표로 비교하되 기존 임시 머리 비율을 최종 정본으로 취급하지 않음 |
| 신체 기준점 | source(36,41) → world position. 실제 위치/충돌은 그대로. 중립 발 밑 약y54, 좌우 발 위치를 별도 납품 |
| 발 접촉 | 각 방향/프레임의 left_foot/right_foot와 planted 여부, 지면 높이 제공. 보행 반 주기12.8 world px 이동에 맞는 접지 구간 설계 |
| 손·무기 | left_hand/right_hand, grip, tip, effect_socket을 source 좌표로224슬롯 제공. 검/활 손잡이와 손의 오차≤1 source px, 동일 몸 변환 사용 |
| 레이어 | front/side: cloak→base→cloth→skin→hair→armor→hood→weapon→effect. up: base→cloth→skin→hair→armor→cloak→hood→weapon→effect. 숨긴 hood 생략, back cloak 아래 armor 강화 가림 유지 |
| 프레임 보정 | 기본(0,0). 필요한 offset은 모든 신체/장비/socket에 동일 적용, source 정수 좌표로 납품. 별도 무기만 눈대중 이동 금지. 현재 런타임은 공통 dst만 사용하며 임의 offset metadata를 읽지 않음 |
| 알파/여백 | 정확한 RGBA/무손실 indexed, 알파0/255, matte 배경 없음. 신규 납품은 모든 비투명 픽셀에 최소2px 셀 여백. 기존 effect/NPC 경계 접촉은 교체본에서 해소 |
| 색 마스크 | 피부3/머리3종×색4/의복색4, grayscale tint 마스크 유지. 가죽/철·후드·망토·맨손·검·활·강화 호환 |
| 순간 타격 | melee2..4에 접촉/잔상, ranged5..7에 화살이 없는 release/recovery 제공. 준비0/1 또는0..4는 보존하되 현 즉시 판정 앞에 삽입 금지 |

자동 검사 순서: 격리 폴더에서 PNG 크기/알파/셀 여백/13레이어 존재/224 body 비어 있지 않음과
socket224 범위·grip 오차를 검사 → Godot import/전체 파싱 → test_dark_pixel_animation 및
test_character_motion_refinement → 실제 visual_character 및 capture → 전체 P1-E/F → 전후 픽셀/발 위치/GIF 검토.
현재 측정 도구는 기존 아트의 socket과 실루엣만 추출한다. 신규 explicit socket/접촉 메타데이터에 대한
grip 오차·planted-foot 검사는 교체 패키지와 함께 추가해야 하며 현재 자동 PASS라고 주장하지 않는다.
실패 시 PNG와 socket을 한 커밋으로 되돌릴 수 있게 취급하고 기존 v23 저장의 마이그레이션은 하지 않는다.

## 잔여 아트 요구와 판단

준비→타격이 보이지 않는 즉시 공격에 적합한 recoil/잔상, 보행의 긴 접지 보폭, 90도 방향 전환 발 자세,
동일 D안의 플레이어/NPC 비율·질감, NPC 상단 여백, 상하 활 손/시위 분리 표현이 필요하다.
임시 도형을 추가해서 이 문제를 숨기지 않았다. 위상 전환과 타격 지연은 개선했지만 발 미끄러짐과
전문 아트 품질이 완성됐다는 판정은 보류한다. 건물 내부의 기능 작업은 기존 판단대로 진행 가능하다.

새 상태의 소유자는 각 PixelWorld의 visual tracker이며 클라이언트 표현 전용이다.
비교용 run opt-in은 그 인스턴스 수명에만 유효하고 저장/RPC로 전파하지 않는다.
socket은 읽기 전용 아트 데이터이고 장비가 없거나 death면 기존처럼 입자가 표시되지 않는다.
범위 밖 주소는 Motion.region의 기존 clamp/fallback을 재사용한다. 권한 로직에 의존성을 추가하지 않았다.
