# DEC-ART-001 — D안 캐릭터 아트 통합 검증

2026-12-13 · 기능 자동 검증 완료 / 최종 시각 품질 승인 보류.

Godot 실제 렌더러에서 메인 씬과 캐릭터를 실행했다. 파싱 오류, 활 손잡이 정렬,
강화 반짝임 반복 문제를 수정했다. 기능 검사의 PASS는 최종 아트 품질 승인을 뜻하지 않는다.
캐릭터 비율·표현 밀도 통일, 보행 접지감, 공격 표현과 즉시 판정의 시차는 남아 있다.

## 브랜치와 보존

- 대상: `art/chapter1-placeholder-assets`.
- 작업 전: `57e8d6b119dbaf4c7d3f3f8f58ae00be35dc3d54`. fetch 후 원격도 동일하여 기준 이후 변경 없음.
- 코드·리소스·검증 증거 작업 후: `6c32419` (`fix(art): validate dark pixel characters in Godot and align bow grip`). 이 문서는 후속 문서 커밋이다.
- 원래 체크아웃 `feature/main-story-waymarker-interaction-v1@9235e4a`, 미추적 `.venv-asset/`, 기존 스태시를 보존했다.
- 별도 작업 트리: `/Users/junheejang/.codex/worktrees/dark-pixel-validation/Vestige`.
- 사용자 지시대로 대상 브랜치에만 커밋/원격 반영한다. main 병합·PR·빌드·AI 이미지 생성 없음.
- Core, world.gd, 기존 전투/능력치/충돌, v23 저장, 조사/유품, 스토리 정본 및 NPC AI 변경 없음.

## 실행 환경과 재현

- macOS 26.7.3 (25G342), Apple M2.
- Godot `4.5.1.stable.official.f62fdbde1`.
- 실행 파일: `/Users/junheejang/Documents/Vestige/.tools/godot/Godot.app/Contents/MacOS/Godot`.
- 실제 렌더러 로그: `OpenGL API 4.1 Metal - 90.5 - Compatibility - Using Device: Apple - Apple M2`.
- `desktop/main.tscn`을 인스턴스화하고 실제 Main/PixelWorld/HUD/대화/생성 미리보기를 캡처했다.
- 캡처는 `TestPaths.path()`의 고유 임시 월드를 사용한다. P1-E/F도 기존 격리 runner/fixture를 사용했다. 실제 사용자 저장을 읽거나 삭제하지 않았다.
- 생성기 재실행에 Pillow 12.3.0과 임시 `/tmp/vestige-dark-pixel-deps`의 NumPy 2.5.5 사용. 기존 가상환경 설치 내용은 변경하지 않았다.

```sh
GODOT_BIN=/Users/junheejang/Documents/Vestige/.tools/godot/Godot.app/Contents/MacOS/Godot
python3 scripts/run_dark_pixel_validation.py --godot "$GODOT_BIN"
# 수정된 검사만 재실행할 경우 --only capture 등 지정 가능
python3 scripts/package_dark_pixel_evidence.py  # Pillow 필요
```

runner는 요청된 import, 두 아트 테스트, 실제 `visual_character.gd`, P1-E, P1-F를 모두 실행한다.
import에는 자동 종료용 `--quit`을 추가했다. 에디터 import만으로 사용되지 않는 테스트의 파싱이
보장되지 않아 모든 GDScript를 `--check-only`로 별도 검사했다. 일부 Godot 파싱 실패는 종료 코드가
0이므로 로그의 `SCRIPT ERROR`도 실패로 판정한다. 렌더 검사에서는 일반 `ERROR:`도 실패다.

## 실제 검사 결과와 개수

최종 원시 증거: [검사 보고](../../artifacts/qa/dark-pixel-character/engine-report.json),
[전체 파싱](../../artifacts/qa/dark-pixel-character/parse-report.json),
[P1-E](../../artifacts/qa/dark-pixel-character/p1e-final/p1e-report.json),
[P1-F](../../artifacts/qa/dark-pixel-character/p1f-final/p1f-report.json).

| 검사 | 최초 결과 | 최종 결과 | 개수/범위 |
|---|---|---|---|
| 에디터/PNG import | 권한 차단 후 재실행 | PASS | 엔진 import, 새 캐시 생성 |
| 전체 GDScript 개별 파싱 | 기존 Environment 충돌, 추가 캡처 하네스 변수 충돌 | PASS | 208 파일. 마지막 하네스 수정도 실제 실행으로 파싱 확인 |
| test_dark_pixel_animation.gd | PASS | PASS | 224 셀 주소·범위, 13 텍스처, 상태 우선순위/수명, NPC 프레임 |
| test_chapter1_placeholder_character_art.gd | FAIL | PASS | NPC/초상화/환경/레거시 레이어 계약 |
| visual_character.gd, 실제 OpenGL | FAIL 1 | PASS | 47 픽셀 비교 검사 |
| capture_dark_pixel.gd, 실제 OpenGL | 하네스 개발 중 FAIL 후 수정 | PASS | 194 항목 = PNG 저장 183 + 동작/연결 확인 11 |
| verify_rules.py (P1-E 내부) | 69 스크립트 중 1 파싱 실패 | PASS | 69 스크립트, 출력된 PASS assertion 1,572 |
| run_p1e_qa.py | 8 PASS / 1 FAIL | PASS | 전체 규칙 1 + 제1장 재실행 8 = 9/9 |
| run_p1f_enet.py | PASS | PASS | fixture, 서버, primary, observer, 같은 생애 재접속 |
| 사람이 직접 조작하는 장시간 플레이 | 미실행 | BLOCKED | 자동화 입력/실제 화면 검사는 수동 플레이 승인을 대체하지 않음 |
| 최종 아트 품질 승인 | 미검증 | FAIL / 보류 | 아래 품질 항목 |

중복 없는 실행 스크립트는 규칙 69 + 렌더 픽셀 1 + 캡처 1 = **71개**이며,
별도 ENet 시나리오 묶음 1개가 있다. 파싱 208개는 별도 집계다.
출력된 PASS assertion/캡처 항목 합계는 **1,813 = 1,572 + 47 + 194**다.
아트 테스트 두 개의 내부 반복 검사는 PASS 라벨을 출력하지 않아 이 1,813에 억지로 합산하지 않았다.
P1-E의 8개 재실행도 중복 가산하지 않았다. 최종 7개 상위 실행 항목 모두 PASS다.
ENet 서버 종료 코드 -15는 runner가 검사 후 의도적으로 terminate한 결과이며, 클라이언트 종료·PASS 마커·서버 오류 로그를 함께 검증했다.

## 수정한 버그와 전후

| 문제 | 원인 | 수정/증거 |
|---|---|---|
| 아트 계약 테스트 실행 불가 | `Environment`가 Godot 내장 클래스명과 충돌 | `VillageEnvironment`로만 이름 변경. 조건 삭제/완화 없음. 최초 로그 `p1e/existing_game_rules.log`, 최종 아트 테스트 PASS |
| +3 검 반짝임 1초 간격 픽셀 비교 실패 | 8fps, 8프레임 리셋이 1초마다 같은 좌표를 만듦. x%3/y%4 경로도 중간 리셋 | `character_art.gd`에서 12프레임(3과 4의 최소공배수)으로 완주. 기존 테스트 그대로 47/47 PASS. 과거 효과가 전혀 움직이지 않았다는 뜻은 아님 |
| 활이 손에서 떨어져 보임 | 활의 실제 손잡이는 로컬 (5,0)인데 원점을 손+(0,-3)에 놓음 | 방향 회전을 반영해 손잡이 (5,0)를 손 좌표에 고정. 생성기와 bow.png 변경. [수정 전](../../artifacts/qa/dark-pixel-character/before/frames-ranged.png), [수정 후](../../artifacts/qa/dark-pixel-character/rendered/frames-ranged.png) |

PNG 파일 압축은 Pillow/플랫폼에 따라 달라질 수 있어 재생성 비교는 디코딩한 RGBA로 수행했다.
실제 픽셀이 변경된 레이어는 bow.png 하나뿐이고 audit.json의 고유 자세 수 197은 유지됐다.

검증 도구 자체에서도 변수명 중복, SubViewport 등록 전 transform 설정 오류, 회피 종료 직후의
잔여 타이머가 별도 공격 fixture에 섞이는 문제를 발견해 수정했다. macOS 창 포커스가 합성 held key를
해제할 수 있어 매 측정 tick에 입력을 재주입/flush했다. 이동 거리·run 전환의 성공 조건은 유지했다.
초기 하네스 파싱 로그는 `parse-capture_dark_pixel.gd.log`에 남아 있고, 최종 결과는 `capture.log`다.

## PHASE A/B — 리소스와 동작

- 72×72 셀 / 288×4032 아틀라스 / 36×36 월드 표시, 4방향 224 슬롯 확인.
- 13 플레이어 PNG와 NPC 보행 PNG 디코딩, 알파 0/255 확인. 실제 렌더에서 불투명 배경 사각형 없음.
- CanvasItem nearest 필터 사용. 기존 반픽셀 월드 배치가 2배 viewport에서 정수 렌더 픽셀이 된다.
- 9개 동작의 모든 방향·프레임을 실제 draw_person/렌더러로 저장했다. 원본 아틀라스 이미지로 대체하지 않았다.
- 정지/이동/방향 전환/공격·피격·회피 우선순위와 death 수명 검사는 PASS.
- 실제 Main 입력 polling으로 1초 이동 후 3.2 월드 단위 이동, 0.55초 이후 visual run, 입력 해제 후 idle을 확인했다.
- 회피 실제 Rules.move/tick 경로로 0.4초 동안 2.32 이동(기존 5.8/초) 확인. 별도 속도 규칙 추가 없음.
- 관찰 기반 death는 기존 visual_character에서 life 생존→죽음→프레임 진행→0.6초 후 완전 투명 및 기존 사망 비표시를 검증했다. 사망 기록/유품 변경 없음.
- 검/활 실제 공격에서 적 HP가 즉시 감소하면서 시각 상태는 첫 프레임이라는 사실을 확인했다. 이는 시간 일치 PASS가 아니라 **불일치 확인**이다.

발 기준점은 [비교 이미지](../../artifacts/qa/dark-pixel-character/rendered/directions-and-feet.png)의 청록 십자다.
정지 신발 밑은 좌표 기준보다 약 6~7 월드 픽셀 아래다. 기존 bodyAnchor (36,41)와 배치가 유지되어,
충돌 좌표를 신발 밑이라고 해석하면 안 된다. world.gd는 캐릭터 원형 collider가 아니라 위치 점에 대해
walkable 영역을 검사한다. [충돌 화면](../../artifacts/qa/dark-pixel-character/rendered/collision.png)의
빨간 건물 사각형은 실제 차단 영역이며 청록 원은 QA 표시이지 캐릭터 collider가 아니다.
이번에 발에 맞춰 충돌을 옮기지 않았다.

## PHASE C/D — 합성과 NPC

피부 3, 머리 3, 머리색 4, 옷색 4를 각각 전 방향 비교했다. 기본 옷/가죽/철 갑옷,
후드·숨김, 망토, 맨손·검·활, 철검/가죽/철 갑옷 +0~+3을 비교했다.
총 31개 대표 외형·장비 설정 × 4방향이며 모든 변수의 데카르트 곱 전수 검사는 아니다.
기존 단궁 강화 외형은 구현되어 있지 않아 +1~+3 단궁 시각 검사는 BLOCKED(미지원)로 분리한다.
새 강화 규칙은 만들지 않았다.

후드 숨김의 원래 머리 픽셀 복원, 뒤쪽 망토의 갑옷 강화 가림, 장비 해제 후 잔광 제거는
실제 픽셀 비교 PASS. 생성 미리보기는 기존 portrait→hero 경로를 재사용하며 선택 외형 전달과
실제 생성창 화면을 확인했다. 모든 외형 조합의 생성창-월드 픽셀 전수 동등성은 검사하지 않았다.

브란/세라/카엘의 전 방향, 초상화, 96개 공개 보행 슬롯을 렌더링했다. 보행 비교는 합성 motion/steps를
사용했으며 고정 NPC에 AI를 추가하지 않았다. 실제 메인 대화창 3개와 기존 거리/시설 우선순위 검사를
확인했다. 이렌 제작 리소스는 runtime ID 바인딩이 없어 sprite/portrait/walk 모두 비노출 검사 PASS.

## PHASE E — 기존 기능 회귀

| 기능 | 실제 검사 근거 | 결과 |
|---|---|---|
| 이동·충돌·방향 | test_animation, navigation regression, Main 합성 키 입력/렌더 | PASS |
| 채집·제작 | foraging, crafting, craft mastery/quality/supply 및 전체 규칙 | PASS |
| 전투·장비 | combat/professions/armor/upgrades/animation, 실제 검·활 화면 | 기능 PASS, 시각 타이밍 FAIL |
| NPC 대화·거리·시설 우선순위 | dialogue integration, 실제 대화 3종 | PASS |
| 조사·증거 | investigation/evidence/witness/chapter1 port/input/reconstruct | PASS |
| 수첩·일지 | chapter1 board/keyboard 모달, record/story UI 검사 | PASS(자동 UI) |
| 건물 출입 | interior 및 navigation regression | PASS |
| 저장·호환성 | save recovery/status, chapter1 save compatibility, v23/world store | PASS(합성 저장) |
| ENet·재접속 | 실제 서버 + 두 클라이언트 + reconnect | PASS |

이 표의 자동 UI 검사를 사람의 플레이 검증으로 확대하지 않는다. 테스트별 원시 목록은
`p1e-final/existing_game_rules.log`에 모두 있다.

## PHASE F — 시각 증거

[증거 목차](../../artifacts/qa/dark-pixel-character/README.md)에 모든 이미지/GIF 링크를 정리했다.
최종 정지 PNG 25개, GIF 9개, 수정 전 PNG 2개를 보관한다. GIF 원료는 실제 렌더 PNG 158개이며,
`rendered/motion/`에 재생성할 수 있다. Git에는 원시 연속 PNG 대신 GIF를 보관한다.
각 상태 GIF는 타이머 합성 비교이고 `world-*` GIF는 실제 월드 규칙 진행을 캡처한 것이다.
이미지와 GIF의 출처를 혼동하지 않도록 별도 이름을 사용했다.

## 미해결 품질 문제와 다음 작업

| 항목 | 판정 | 필요한 후속 |
|---|---|---|
| 플레이어/NPC 표현 통일 | FAIL | 플레이어의 단순한 면과 NPC의 고밀도 질감·비율 차이가 큼. 동일 D안 기준으로 손작업 수정 |
| 보행 접지감/달리기 전환 | FAIL | 0.55초에서 steps 배수가 2.0→2.5로 바뀌어 위상 연속성을 보장하지 않음. 속도는 그대로인데 보폭/기울기 증가. 시각 전용 위상 보존 및 발 접지 프레임 필요 |
| 활 당김 | 개선 후 보류 | 손잡이 이탈은 수정. 당기는 손·시위의 관절 표현과 상하 방향 가독성은 추가 아트 필요 |
| 공격 판정/시각 시점 | FAIL | 즉시 HP 감소, melee 타격 효과는 frame2(약125ms) 이후, 활 화살 제거는 frame5(약437.5ms), 기존 projectile은200ms. 기존 판정은 보존 |
| 사망·회피 자연스러움 | 보류 | 수명/이동 기능은 PASS. 몸통 회전 위주의 표현으로 무게감·발 접지 부족 |
| 셀 경계 여백 | 보류 | effect의 melee 좌우 일부 4셀은 경계에 닿고 NPC 보행 128셀은 상단에 닿음. source 상단 여백과 bob -1의 잘림 가능성을 아트 수정에서 점검. import 오류나 이웃 셀 누출은 관찰되지 않음 |
| 강화 입자의 무기 추적 | 보류 | +3 검 입자는 손/검끝 관절이 아니라 캐릭터 기준 고정 위치. 공격 중 무기와 더 정밀한 동기화 필요 |
| 장시간 플레이/다양한 해상도 | BLOCKED | 이번 자동화 이외 사람 플레이 및 별도 화면 배율 검증 필요 |

공격 시점 정합성을 위해 권한 판정을 지연하거나 RPC/저장 타이머를 추가하는 변경은 이번 범위 밖이다.
별도 제안: 기존 즉시 판정에 맞는 시각 타격 시작을 우선 검토하고, 준비 동작을 유지하려면 전투 계약·
입력 지연·멀티 보간 영향을 먼저 설계한다. 이동 위상 개선은 presentation history 안에서만 수행하고
기존 속도/기력/steps 저장 값을 바꾸지 않는 방향이 적합하다.

건물 내부 **배치·충돌·상호작용의 기능 제작에는 진행 가능**하다. 그러나 캐릭터 최종 아트 승인과
내부 환경의 최종 비율/질감 확정은 **보류**한다. 우선순위는 D안 캐릭터 비율 통일 → 보행/달리기 접지·
위상 → 공격 표현 계약 → NPC 여백/상하 방향 손작업 보완 → 사람 플레이 검증이다.

새 런타임 인터페이스/Manager/Autoload는 없다. 새 하네스는 테스트 실행 중에만 상태를 소유하고
기존 main scene, Node2D, SubViewport, 신호, 임시 TestPaths, 회귀 runner를 재사용한다.
테스트 스크립트를 실행하지 않으면 비활성이고, 오류는 비정상 종료/로그로 남으며 별도 저장 필드나 RPC를 만들지 않는다.
