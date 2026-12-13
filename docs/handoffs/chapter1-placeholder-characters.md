# Chapter I 임시 인물 아트 — 단계 2 (2026-12-13)
기준: art/chapter1-placeholder-assets@da46a2941. 원본 직접 작성 SVG 8개(4인 × 정면 도트/픽셀 초상). DEC-05 외형/연령 미확정 상태 유지. 참고: design/chapter1-character-bible-v01:docs/story/CHAPTER1_CHARACTER_BIBLE_DRAFT.md, 기존 chapter1_content_assembly.gd NPC_LOOKS. 외형은 임시 표현이고 최종 설정 아님.
- 브란: 회색 머리, 푸른 작업복과 앞치마. 세라: 적갈색 머리, 보랏빛 옷과 책. 카엘: 갈색 머리, 녹회색 여행 망토. 이렌: 올리브색 약초사 작업복과 주머니(작가용 제안).
- 기존 공개 NPC 3명만 art_key로 마을 표식 렌더와 T 대화 초상에 연결. 좌표와 대화 세션/선택/권한/저장/조사/관계/증거/서사 변경 없음. NPC 스프라이트에 보이는 소품은 실제 아이템이나 증거가 아님.
- 이렌 파일 두 개는 제작 참고용이며 runtime 키/대화/지도/회상에 연결하지 않는다. 생사·행방을 확정하지 않음.
- 정면 도트 원본32×52, 실제16×26, 기존 캐릭터 기준점 유지. 고정 NPC 전용이며 플레이어 및 기타 NPC 동적 장비/방향/애니메이션 기존 경로 유지. 96×96 초상은 기존 페이지 패널의 왼쪽112×112 영역에 T 대화에서만 표시; 일반 페이지/기록 의뢰/종료/연결 실패 때 숨김. 미등록 키는 기존 도트 또는 초상 없는 페이지로 처리.
- manifest.json은 제작 명세이며 현재 런타임은 chapter1_character_art.gd의 명시적 preload 매핑을 사용한다. PNG로 교체할 때 키·표시 크기·기준점 유지, preload 경로 및 manifest 함께 업데이트. 명시 preload로 기존 NPC 아트에 대한 export 의존성 확보. SVG import 필요.
- 외부 원본 사용 없음. 최종 고해상도 회화 초상, 4방향/이동 프레임, 음성 미제작.
- 추가 검사: test_chapter1_placeholder_character_art.gd (텍스처 규격, 이렌 미등록). Godot 환경 부재로 실행하지 않음. 로컬 import 후 검사 실행하고 신규 QA 저장에서 세 NPC T 대화 및 선택, ESC, N/J/기록 의뢰, 재접속, 텍스트 가독성, 기존 캐릭터 동작 확인. 기존 1572 PASS는 재검증되지 않음.
