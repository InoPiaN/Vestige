# DEC-ART-001 실제 엔진 검증 증거

Godot 4.5.1 / macOS 26.7.3 / Apple M2 / OpenGL Compatibility.
원본 아틀라스가 아니라 실제 Main/PixelWorld/CharacterArt/SubViewport의 결과다.
자세 비교표는 합성 상태를 주입했고, `world-*.gif`는 실제 월드 규칙으로 진행했다.
입력 자동화는 사람의 플레이 검증과 구분한다.

| 증거 | 경로 |
|---|---|
| 잿빛 마을 메인 씬 | [village](rendered/village.png) |
| 주요 NPC 대화 | [브란](rendered/dialogue-bran.png), [세라](rendered/dialogue-sera.png), [카엘](rendered/dialogue-kael.png) |
| 4방향, NPC, 청록색 위치 기준점 | [directions-and-feet](rendered/directions-and-feet.png) |
| 실제 건물 충돌/상호작용 범위 | [collision](rendered/collision.png) |
| 9개 동작 전 슬롯 | `rendered/frames-{idle,walk,run,melee,ranged,guard,dodge,hit,death}.png` |
| 외형/장비 | `rendered/equipment-{down,left,up,right}.png` |
| NPC 보행 | `rendered/npc-walk-{bran,sera,kael}.png` |
| 생성 미리보기 | [creation-preview](rendered/creation-preview.png) |
| 4방향 동작 GIF | [보행](rendered/walk.gif), [검](rendered/melee.gif), [활](rendered/ranged.gif), [회피](rendered/dodge.gif), [사망](rendered/death.gif) |
| 실제 월드 규칙 GIF | [이동](rendered/world-walk.gif), [회피](rendered/world-dodge.gif), [검](rendered/world-iron_sword.gif), [활](rendered/world-shortbow.gif) |
| 활 정렬 수정 전후 | [전](before/frames-ranged.png), [후](rendered/frames-ranged.png) |

GIF는 Godot PNG 프레임을 50ms 간격으로 묶었다. 4방향 GIF만 빈 영역을 잘랐다.
타이머별 비교 GIF의 death는 0.6초 이후 숨김, 게임의 관찰 기반 죽음은 기존
`visual_character.gd`에서 살아 있음→죽음→진행→소멸을 픽셀로 검증한다.
월드 GIF는 자동화된 시뮬레이션이며 물리적인 키보드 수동 플레이 녹화는 아니다.

최종 결과: `engine-report.json`, `parse-report.json`, `p1e-final/`, `p1f-final/`.
초기 실패: `p1e/existing_game_rules.log`(내장 클래스명 충돌), `visual-before.log`(1초 주기 별칭).
`png-audit.json`은 투명도·셀 경계 접촉·해시, `rendered-sha256.json`은 렌더 결과 해시다.
경계 접촉은 잘림 가능성의 진단이며 자동 PASS를 뜻하지 않는다.

재현:

```sh
python3 scripts/run_dark_pixel_validation.py --godot /absolute/path/to/Godot
# Pillow가 설치된 Python으로 GIF 묶기
python3 scripts/package_dark_pixel_evidence.py
```

원시 PNG 시퀀스는 `rendered/motion/`에 재생성된다. Git에는 대응 GIF를 보관한다.
상세 판정과 미해결 품질 문제는 `docs/handoffs/chapter1-character-art-validation.md` 참조.
