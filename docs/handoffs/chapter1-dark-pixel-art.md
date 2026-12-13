# DEC-ART-001 · D안 실제 에셋 적용 1차
기준 art/chapter1-placeholder-assets@aeb824504. 승인된 다크 픽셀 리얼 시안의 아트 부분을 직접 잘라 분리/투명 마스크/크기 조정/인덱스 PNG 변환하였다. 전체 시안 이미지를 배경으로 사용하는 방식이 아니다. 실제 PNG 아틀라스 2개를 등록하여 런타임 렌더러가 개별 영역을 사용한다.
- 캐릭터: 브란/세라/카엘의 정면 도트 및 초상 교체. 이렌은 같은 아틀라스에 있으나 공개 런타임 ID에서 제외. 외모는 임시 설정이며 미확정 연령이나 사건의 진실을 새로 확정하지 않음.
- 환경: 주택/대장간/서재/예배당 폐허/고사목/등불 교체. 나무 2종은 같은 원본을 서로 다른 tint로 사용. 지면은 기존 길 마스크의 위치를 유지하면서 냉회색 돌길 및 밝기 변화 적용. 기존 조사 표식은 이전 SVG 사용. 대장간 그림 자체에 연기 포함.
- UI: 공유 페이지 패널에 짙은 배경, 금갈색 테두리, 밝은 글자 적용. 선택지, 내용, 세션, 저장, 단축키 및 데이터 계약 유지.
- 렌더러는 기존 월드 좌표/크기 기준을 유지. 건물 표시 크기/앵커는 기존 충돌 범위를 참고해 결정했으나 실제 조작/시각 검증 필요. 플레이어·기타 NPC의 방향별 애니메이션·장비 조합은 기존 코드 유지. 실내 전용 아트, 4방향 캐릭터 시트, 신규 조사 소품, BGM 및 별도 조명/날씨 시스템은 아직 미제작.
- 파일: desktop/art/dark_pixel/manifest.json, characters_atlas.png, environment_atlas.png. 기존 SVG와 이전 단계 문서는 역사/롤백 용도로 보존. 런타임 매핑은 art/placeholders의 두 어댑터를 유지하며 새 PNG에 연결한다. 에셋 교체 시 atlas region과 앵커/표시 크기 준수.
- 정적 검증: 원본 PNG와 Git blob SHA 일치 확인. Godot 4.5.1 import, 신규 테스트, 실제 실행, 저장/멀티 회귀는 NOT_RUN. 기존 1572 PASS를 이 커밋의 검증 결과로 인용하지 않는다.
- 로컬: Godot editor에서 desktop/project.godot import, headless --path desktop --script res://tests/test_chapter1_placeholder_character_art.gd, 신규 QA 저장으로 이동/E/T/N/ESC 및 타 지역 검증. 실제 사용자 저장 미사용.
