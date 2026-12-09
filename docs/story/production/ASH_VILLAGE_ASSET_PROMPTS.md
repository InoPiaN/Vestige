# 잿빛 마을 전문 AI 제작 프롬프트 v1.0
2026-12-09. DEC-WORLD-005 A 및 사용자 추가 의견 기반. 제작 명세 텍스트만 제공. 결과물 미생성/미등록(외부 전문 AI 기준).
## ENV-MASTER-01
상태 brief_ready. [환경 마스터 브리프](ASH_VILLAGE_ENV_MASTER_BRIEF.md) 참조. 이미지 전문 AI에 전달. 기존 대화 이미지 사용 여부는 사용자 선택.
Prompt:
Create a cohesive environment concept reference board for VESTIGE: ASH VILLAGE. The dominant mood is deep muted charcoal and grey-green darkness, with only faint human warmth like a lantern just before it goes out. Show an inhabited, maintained medieval fantasy settlement after rain on an overcast morning, not a burned or abandoned village. Weathered low stone foundations, aged timber, matte grey roofs, damp dirt, gravel and sparse moss. Restrained tiny amber windows and lanterns, no strong bloom. Include a wide painterly key visual, a matching readable top-down pixel-art gameplay concept, consistent studies of dwelling, record hall, blacksmith and repaired empty house, an old stone waymarker without a finalized emblem, a worn supply facility, material samples and palette. Keep building materials, silhouette and lighting consistent. Short labels only. No fixed map coordinates, invented heraldry, religious symbols, fire disaster, ghosts or magical effects. This is a concept board, not a production tileset.
Review: darkness with subtle warmth; inhabited and maintained; matching pixel/painterly visual language; readable doors/paths; no invented canon or engine dimensions.
## TILE-GROUND-01
상태 brief_ready; 최종 제작은 ENV-MASTER-01 승인 및 Codex 실제 타일 규격 확인 의존. 픽셀 전문 AI에 전달할 초안.
Prompt:
Create a modular top-down pixel-art ground tileset for VESTIGE Ash Village, using the approved ENV-MASTER-01 reference. Low-saturation charcoal grey-green and worn grey-brown, restrained detail. Include wet compacted dirt, irregular gravel, worn stone paving, dark grass, sparse moss, shallow puddles, and clean transitions between dirt, paving and grass including edge and corner variants. Consistent pixel grid, tile dimensions, projection and lighting as provided by the Godot project. Seamless repeatable base tiles, coherent edge transitions, distinct navigable surfaces. No baked lantern glow, no perspective scene, no buildings, no characters, no text inside tiles, no blur, no anti-aliased edges, no arbitrary tile size. Export an aligned atlas and a small sample assembled map separately if supported.
Review: pixel-grid alignment, seamless repeat, corner/edge transitions, navigability contrast, no baked local light, correct project dimensions and atlas metadata. Actual size, terrain mask and file naming set after Codex inventory.
## 다음 브리프 순서
TILE-BUILDING → BUILDING-SET → INTERIOR-SET → PROP-SET → CINEMATIC-SET → AMBIENCE-SET. 기존 ACT I 에셋 목록과 중복되지 않도록 대응표를 유지한다.
