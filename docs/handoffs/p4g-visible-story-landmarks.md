# P4-G NPC·조사 장소 표시 수정 — 2026-12-04
브랜치 codex/p4g-visible-story-landmarks, 시작 ec6a3bf. 상태: 구현 및 자동/실제 렌더 확인 완료, 사용자 재검증 대기. P5 코드 구현 없음.

## 실제 사용자 결과와 원인
사용자는 이동/접근 가능, 세라 안 보임, 이렌 집 식별 불가를 보고했다. 기존 수동 QA 전체 PASS가 아니다.
Chapter1Dialogue.NPCS에 브란/세라/카엘의 이름/좌표/대화 반경이 있지만 PixelWorld는 World.PLACES, 여행 NPC, 장식 주민, world.people만 그렸다. 제1장 대화 NPC는 이 목록에 없으므로 활성 상태/접근 가능과 무관하게 외형이 없었다.
E01은 등록 target last_promise(16,7)와 조사 규칙만 존재했다. World.PLACES의 언덕집(7,13)은 다른 기존 시설이며 이렌 집을 그리는 코드/명칭은 없었다. source 문자열이 곧 건물 배치를 의미하지 않는다.
QA 실행기는 Main/PixelWorld/start_single의 일반 경로를 그대로 쓰고 저장 경로만 바꾼다. 따라서 QA 전용 초기화 오류가 아닌 공통 표시 누락이다. 카메라 문제는 아니며 모든 좌표는 기존 16px/tile, 마을480×320 및 기존 viewport transform을 그대로 사용한다.

## 변경과 재사용
- chapter1_content_assembly.gd: 등록된 어댑터/대상에서 public presentation 목록 작성. NPC 좌표/이름/반경은 기존 Dialogue, 집 표식 좌표/반경은 검증된 E01 target 재사용. 외형은 콘텐츠 측 임시 look 데이터로 분리. 비활성도 공개 장소/인물 이름은 보존하되 이용 불가 안내.
- main.gd: 공통 refresh에서 목록을 view에 전달. single/client 모두 같은 경로. QA 전용 분기 없음.
- pixel_world.gd: content_markers 입력을 기존 hero/CharacterMotion/CharacterPainter 및 box/draw_string으로 표시. NPC명/증거ID/장 이름을 renderer가 판별하지 않는다. 근접 T/E 안내, 다른 지역/사망/offline/거리 밖 안내 차단. Core/Registry/Manager 추가 없음.
- test_content_presentation.gd: 정상 초기화/등록 누락/저장 불변/4대상 안내/비공개 데이터 제외/비활성/지역/사망/거리 12검사.
- capture_content_presentation.gd: 실제 Main/PixelWorld의 합성 월드로5장 촬영. 좌표를 지정하는 렌더 검사이며 사람의 이동 QA 아님.

이렌 집은 이름과 작은 입구 책장으로 표시한 임시 장소 표식이다. 신규 외벽/내부 맵/충돌 영역은 만들지 않았다. 기존 NPC도 기존처럼 별도 solid collider가 없으며 이동 규칙을 바꾸지 않았다. 최종 캐릭터 아트는 콘텐츠 look/표현 리소스와 기존 renderer 교체로 처리하고 대화/조사 규칙은 유지한다. 최종 집 외벽 추가는 시각 경계와 충돌/접근 설계를 함께 검토해야 한다.

## 위치와 화면
| 대상 | 타일 좌표 | 이동 안내 |
|---|---|---|
| 브란 | (7,7.5) | 시작점에서 왼쪽 위, 대장간 오른쪽 |
| 세라 | (12,4.5) | 시작점에서 위쪽 오른편, 기억의 서재 오른쪽 |
| 카엘 | (17,14) | 시작점에서 오른쪽 아래, 장터 동쪽 |
| 이렌의 집 표식/E01 | (16,7) | 시작점에서 오른쪽 위, 사냥꾼 북쪽 책장 표식 |

접근 반경은 모두 기존1.125타일 미만. 이름은 상시, T/E 안내는 근접 시 표시한다. 동일 이름/좌표를 위한 새 NPC 상태를 world.people에 만들지 않았다.
[전체 화면](../architecture/validation/p4g-visible/overview.png) · [세라](../architecture/validation/p4g-visible/sera.png) · [브란](../architecture/validation/p4g-visible/bran.png) · [카엘](../architecture/validation/p4g-visible/kael.png) · [이렌 집](../architecture/validation/p4g-visible/irene-house.png).
실제 macOS Godot4.5.1 OpenGL 화면5장을 촬영하고 외형/이름/근접 안내를 눈으로 확인했다. 헤드리스 합성 이미지가 아니다. 사용자의 실제 조작 완료 증거로 대신하지 않는다.

## 검증
전체1332 PASS = 기존1320 + 신규12, FAILURES []. [로그](../architecture/validation/p4g-visible/rules.txt). 기존 navigation43검사는 실제 World.move 경로로 모든 조사 대상/NPC 접근, 기존 건물 충돌, E/T/N 연결을 확인한다. 그 외 조사·수첩·저장·생애 회귀 유지.
Core 경계 검사도 전체 runner 선행으로 PASS. 실제 ENet는 이번 재실행하지 않았으며 이전 P4 PASS와 구분한다. RPC/저장/충돌 규칙 변경 없음. 초기 단독 헤드리스 실행의 macOS CA 접근 경고는 스크립트 오류와 구분했다.

## 재실행과 다음 확인
[기존 격리 실행 명령](p4-review-p5-plan.md)의 worktree 경로에서 이번 브랜치 소스로 실행한다. 새 QA 폴더를 생성하거나 본인이 만든 QA 경로를 재사용하고 실제 사용자 저장은 복사하지 않는다.
세라/브란/카엘 이름을 따라 걸어가 T로 대화, 이렌 집 책장 가까이 E, N 기록을 확인한다. 비활성 실행은 --disable=chapter1.dialogue 옵션으로 재시작하여 이름 보존/이용불가 안내를 확인한다. 사람이 확인한 결과만 MANUAL_QA에 기록한다.
사용자 저장/다른 worktree/기존 stash 보존. 원격 push/main 병합/신규 스토리/유료 API/이미지 생성 없음.
