# Asset Pipeline — Visual Direction C
2026-11-28. 현재는 설계/검증 게이트 정의이며 신규 이미지 생성·PixelLab 호출·승인 에셋 적용은 수행하지 않는다.

## 소유권과 상태
논리 NPC ID → visual_profile ID → 명시적 resource manifest → Presentation Node. 관계/지식/퀘스트에서 Texture 경로를 참조하지 않는다. manifest는 역할별 gameplay_sprite/portrait/cutscene을 구분하고 approval_ref, source_file, license_ref, version, checksum, validation_status를 가진다(목표 설계, loader 미구현).
논리 상태에는 sprite 경로/표정 이미지를 저장하지 않는다. 승인된 상태→표정 매핑은 Presentation 계층에 두고, 리소스 누락 시 기존 절차형 그래픽을 유지한다. 후보 파일은 정식 리소스와 다른 경로에서 검증하며 승인 마스터를 덮어쓰지 않는다.

## 세라 승인 게이트
1. Master v1.1과 초상화4종 원본·승인 기록 확인. 갈색 머리/둥근 안경/남색 리본/기록 관리 복장 보존.
2. PixelLab 기존 패키지 확인. 새 제작/크레딧 사용은 별도 명시 승인 없이는 호출하지 않음.
3. 자동 검사: 파일 존재/PNG/256×256/RGBA 및 실제 투명 영역/64×64 셀/4방향×4프레임/리소스 경로. 방향 행 순서·idle/walk·발 기준점·FPS는 패키지 명세 확인 전 임의 확정하지 않음.
4. 시각 QA: 실루엣·액세서리·발 고정·프레임 연결·알파 가장자리·방향별 일관성. 해상도 통과만으로 애니메이션 품질을 승인하지 않음.
5. 필요 시 Aseprite/Pixelorama 보정, 원본 보존과 변경 기록.
6. 기존 스케일 비교: 게임은480×320 월드를2배 표시하며 기존 hero는 character_detail을0.5배로 그린다. 64×64 셀을 그대로64월드픽셀로 적용하지 않는다. 실제 발 위치/화면 실루엣을 측정해 스케일을 정한다.
7. 격리 테스트 씬, nearest 필터와 실제 Godot import 검사, 대화 portrait/상태 전환, 에셋 교체 전후 논리 상태 불변 검사.
8. 사용자 승인 후 기존 NPC에 연결. 승인/검증 실패 시 placeholder 유지.

## 오디오 (연결 설계만)
지역/상황/장면의 논리 cue → AudioStream 리소스 표 → Presentation 재생 Node. 게임의 증거/관계 상태를 오디오 파일에 의존시키지 않는다. BGM 단일 재생 소유자, 중복 재시작 방지, 전환/fade, BGM/SFX 음량, pause/resume을 계약으로 정의한다. 새 Autoload는 필요성 검증 전 추가하지 않는다.
Only a Whisper Through the Night는 후보곡이다. 원본 파일/사용 권한/라이선스/마스터 승인 확인 전 정식 에셋으로 포함하지 않는다. 음악 제작·편곡·다운로드 없음.
