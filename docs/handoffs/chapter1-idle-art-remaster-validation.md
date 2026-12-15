# ART-CHAR-002-01 — 정지 아트 후보 엔진 검증

2026-12-14 · **기능 검증 PASS / 최종 아트 품질 승인 보류**.

## 기준·환경·변경 범위

- 브랜치 `art/chapter1-placeholder-assets`, 기준 `7eff9c3915b1f8c1a8ff8d20268b44b274f22f30`.
- 기존 작업 트리 HEAD b16dbb1에서 원격 변경17개 파일을 검토한 뒤 기준으로 fast-forward했다. 기준 이후 원격 변경 없음.
- 미추적 이전 QA 프레임·Godot import/UID 파일 및 기존 스태시는 보존했다.
- Godot `4.5.1.stable.official.f62fdbde1`, macOS26.7.3, Apple M2, 실제 OpenGL Compatibility 렌더러.
- 실행 파일 `/Users/junheejang/Documents/Vestige/.tools/godot/Godot.app/Contents/MacOS/Godot`.
- 메인 씬은 `desktop/main.tscn`을 그대로 인스턴스화했고, Main/PixelWorld/portrait/실제 대화 UI를 재사용했다.
- 사용자 저장을 읽거나 삭제하지 않았다. 기존 TestPaths와 P1-E/F의 고유 임시 경로·합성 fixture를 사용했다.
- 이번 검증에서 수정이 필요한 런타임 기술 오류는 발견되지 않았다. 코드 변경은 검증 도구/fixture/기록에 한정한다.
- **신규 정지 PNG, 기존 보행·전투 아틀라스, 무기/socket, Core, 저장, 전투, 스토리, main 코드 모두 미변경**. main 브랜치 병합 없음.

## 실제 실행 결과

명령·종료 코드·로그: [engine-report.json](../../artifacts/qa/art-char-002-01/engine-report.json).
파싱 파일 목록: [parse-report.json](../../artifacts/qa/art-char-002-01/parse-report.json).

| 검사 | 결과 | 측정 개수/내용 |
|---|---|---|
| Godot 에디터 import | PASS | 신규10개 PNG 포함, 오류 없음 |
| 전체 GDScript 개별 파싱 | PASS | 213개 파일 |
| test_idle_remaster_art.gd | PASS | 219개 PASS 라벨, 16 idle×13 레이어 route; non-idle208×13 fallback도 내부 검사 |
| 기존 test_dark_pixel_animation.gd | PASS | 224 슬롯, 상태/수명/텍스처/NPC 계약 |
| 기존 placeholder 아트 검사 | PASS | NPC/초상화/환경 및 레거시 레이어 |
| 실제 visual_character.gd | PASS | 47개 픽셀 비교 |
| 실제 capture_idle_remaster.gd | PASS | 277항목: PNG 저장264개+연결/동작 확인13개 |
| 전체 게임 규칙 회귀 | PASS | 71개 test 스크립트, 1,838 PASS 항목 |
| P1-E | PASS | 전체 규칙1+제1장 재실행8=9/9 |
| ENet P1-F | PASS | 실제 서버·두 클라이언트·같은 생애 재접속, 스크립트/패킷 오류 없음 |
| 소스 손/무기 정렬 | PASS | 32개(4방향×4프레임×검/활), 최대 거리0 source px |
| 정지 PNG 구조·알파·여백 | PASS | 10레이어, 각16셀 비어 있지 않음, 288×288, 알파0/255, 최소2px 여백 |
| 사람이 직접 조작하는 장시간 플레이 | 미실행 | 실제 렌더/합성 입력 검증과 별도 |

실행 스크립트는 중복 제외73개(규칙71+픽셀1+캡처1), 별도 ENet 시나리오1묶음이다.
출력된 PASS/캡처 항목 합계는 **2,162=1,838+47+277**이며 파싱213개와 Python 정렬32개는 별도다.
idle 검사219개는 전체1,838에 포함하므로 재가산하지 않았다. 내부 무라벨 반복 및 P1-E 재실행도 중복 가산하지 않았다.
이전 QA의 PASS 수를 이번 결과로 재사용하지 않았다. ENet 서버 -15는 runner의 검사 후 의도적 종료다.

기존 이동/충돌/채집/제작/전투/장비/NPC 대화/조사·증거/수첩·일지/건물 출입/저장·복구·호환성을
전체 회귀에서 실행했다. 세부 스크립트별 결과는 `p1e-final/existing_game_rules.log`에 보존했다.

## 필수 화면 확인

| 요구 항목 | 확인 결과/근거 |
|---|---|
| 신규 손과 기존 검·활 | audit의 손잡이 좌표에 skin 알파와 실제 무기 손잡이 색 픽셀이 정확히 겹침. 32개 모두0px. 실제 4방향 장비 화면에서도 분리된 손잡이/공중 무기 현상 미관찰 |
| 피부/머리/색 | 피부3, 헤어3, 머리색4, 의복색4 각각 전 방향 비교. 기존 픽셀 변경 검사 유지 |
| 장비 | 기본옷, 가죽/철 갑옷, 망토, 후드/숨김, 맨손/검/활 및 기존 철검·갑옷 강화 비교 |
| 후드 숨김 | 원래 머리 픽셀로 정확히 복원하는 기존 검사 PASS |
| 망토/강화 | 뒤쪽 갑옷 강화 가림, 장비 해제 후 잔광 제거 검사 PASS |
| 생성 미리보기 | 실제 생성창에 신규 정지 외형 표시. 선택 look 전달 및 기존 portrait→hero 경로 정상 |
| NPC 비교 | 플레이어 구/신규와 브란·세라·카엘을 동일2배 배율·4방향으로 한 화면에 렌더 |
| 정지→보행 | 프레임 누락/범위 오류 없이 기존 walk로 전환. 외형 불연속은 아래 별도 품질 항목 |

외형·장비 비교는31개 대표 설정×4방향이며 모든 변수의 데카르트 곱 검사는 아니다.
정렬 검사는 소스 픽셀 측정과 실제 합성 화면 관찰을 구분했다. 0px는 선택한 그립점의 겹침을 뜻하며,
손이 무기를 감싸는 해부학적 자연스러움이나 모든 장비 조합의 손 가림까지 승인하는 수치는 아니다.

## 실제 렌더링 산출물

모두 [artifacts/qa/art-char-002-01](../../artifacts/qa/art-char-002-01/README.md)에 보관한다.

- [기존/신규4방향 및 NPC 동일 화면](../../artifacts/qa/art-char-002-01/rendered/old-new-npc-directions.png)
- [외형·장비 정면](../../artifacts/qa/art-char-002-01/rendered/equipment-down.png), [좌](../../artifacts/qa/art-char-002-01/rendered/equipment-left.png), [후면](../../artifacts/qa/art-char-002-01/rendered/equipment-up.png), [우](../../artifacts/qa/art-char-002-01/rendered/equipment-right.png)
- [잿빛 마을 실제 메인 화면](../../artifacts/qa/art-char-002-01/rendered/village.png)
- [캐릭터 생성 미리보기](../../artifacts/qa/art-char-002-01/rendered/creation-preview.png)
- [정지 GIF](../../artifacts/qa/art-char-002-01/rendered/idle.gif)
- [정지→보행 GIF](../../artifacts/qa/art-char-002-01/rendered/idle-to-walk.gif)

비교 GIF의 위쪽은 기존 아트, 아래쪽은 신규 아트다. Godot에서 각 시퀀스를 50ms 간격으로 40장씩 캡처했다.
GIF 인코딩 과정에서 연속된 동일 화면을 합쳐 정지는 5프레임, 정지→보행은 19프레임으로 저장됐다.
두 GIF 모두 2초간 재생하며 보행은 1초에 시작한다. 비교 화면의 동작은 테스트가 지정한 시간과 상태를 따른다.

기본 산출물은 PNG 26개와 GIF 11개다. 연속 PNG 238개는 `rendered/motion/`에 재생성되며,
그중 전환을 측정한 원본 2장도 Git에 별도로 보관했다.

기존 비교는 b16dbb1의 실제 character_art.gd를 테스트 전용 fixture로 보존하여 렌더링했다.
공유하는13개 원본 레이어는 기준 커밋과 바이트/해시가 동일함을 확인했다. fixture는 제품 코드에서 참조하지 않는다.

## 정지→보행 및 비율 평가

기본 머리0의 신체 알파 높이는 이전49~50 source px, 신규50~51 source px다. 표시 배율0.5에서
각각24.5~25 및25~25.5 world px다. 신발 밑 y54와 신체 기준(36,41)은 유지됐다.
정지 후보의 더 작은 머리와 길어진 의복·두꺼운 부츠는 기존보다 성인 비율에 가까운 인상을 주지만,
브란·세라·카엘의 질감·머리 실루엣과 완전히 통일됐다고 판단하지 않는다.

Godot의 [원본 19번 화면](../../artifacts/qa/art-char-002-01/rendered/motion/idle-to-walk-19.png)과
[원본 20번 화면](../../artifacts/qa/art-char-002-01/rendered/motion/idle-to-walk-20.png)을 비교했다.
0.95초의 idle 2에서 1.00초의 walk 0으로 바뀔 때 각 72×72 셀에서 RGB가 달라진 픽셀 수를 셌다.

| 방향 | 기존 정지→기존 보행 | 신규 정지→기존 보행 |
|---|---:|---:|
| down | 270 | 855 |
| left | 243 | 708 |
| up | 246 | 855 |
| right | 231 | 684 |

이 표본에서 신규 정지 아트의 전환 시 변경 픽셀 수는 기존의 약 2.9~3.5배였다. 이 값은 해당 두 자세의 차이만 나타낸다.
정지의 작은 머리·긴 상의·부츠 질감이 보행의 큰 머리·짧은 상의·단순한 다리로 바뀌며,
특히 옆모습의 몸통 폭과 머리 비율 변화가 눈에 띈다. 반대로 정지로 돌아올 때도 같은 불연속이 예상된다.
보행/전투 아틀라스는 요청 범위 밖이므로 수정하지 않았다. 기존 발 미끄러짐도 이번 정지 후보에서 해결됐다고 주장하지 않는다.
측정 원본은 [transition-measurements.json](../../artifacts/qa/art-char-002-01/transition-measurements.json)이다.

## 파일·재현·최종 판단

추가: `capture_idle_remaster.gd`, 테스트 전용 `fixtures/qa002_character_art.gd`, `audit_idle_remaster_alignment.py`.
기존 capture에 no-op 확장 hook을 추가하고 runner에 `--idle-remaster`, GIF 묶기에 선택적 정지 시퀀스를 추가했다.
기존 검사 조건을 삭제하거나 완화하지 않았다. 실제 후보 아트 및 runtime 렌더링 코드는 수정할 필요가 없었다.
신규 테스트 노드는 실행 중에만 존재하며 기존 Node2D/SubViewport를 재사용하고 저장/RPC/권한 필드를 추가하지 않는다.

```sh
python3 scripts/run_dark_pixel_validation.py --godot /absolute/path/to/Godot --output artifacts/qa/art-char-002-01 --idle-remaster
python3 scripts/audit_idle_remaster_alignment.py  # Pillow 필요
python3 scripts/package_dark_pixel_evidence.py --output artifacts/qa/art-char-002-01
```

**기술적 통합: TESTED/PASS. 최종 아트 승인: 보류.** 정지 후보의 선택·장비 합성·기존 기능은 정상이다.
다음 작업은 ART-CHAR-002-02의 보행32슬롯을 승인된 정지 비율에 맞추는 제작이며, 기존 규칙을 변경하거나
임시 효과로 외형 차이를 가리지 않는다. 보행 제작과 별도로 정지 비율/질감에 대한 사용자 아트 승인이 필요하다.
