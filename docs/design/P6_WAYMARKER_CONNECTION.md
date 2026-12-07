# P6-D 기존 길표식 연결 검토

상태: 검토 완료 / 실제 활성화 보류. 원본 `feature/main-story-waymarker-interaction-v1@9235e4a`의 구현을 읽었으며 브랜치 병합/원문 수정 없음.

| 기존 요소 | 현재 재사용 지점 | 처리 |
|---|---|---|
| village (3,16), radius 1.25 | content/inspection_targets.gd 위치·지역·거리·생존·직접 조종 검사 | 승인 후 target 데이터로 선언 가능 |
| single/server, 요청 생애 | InteractionContent 및 main의 인증된 peer→actor→life 매핑 | 별도 권한 계층 생성 불필요 |
| 사건 완료/중복/지식 선행 조건 | MainStoryDirector schema2 / story_progress_content | 장면 ID와 승인된 완료 조건 매핑 필요 |
| E키 안내 및 입력 | 기존 조사 대상 조립/InspectionTargets.execute | 기존 main 전체 반입 불필요 |
| N 수첩과 개인 증거 | 기존 main_story_waymarker의 전용 notebook은 현재 미연결 | 제1장 증거 ID에 병합하지 않고 별도 투영 계약 필요 |
| main_story snapshot 비공개 처리 | 기존 helper의 타인 제거 원칙 | 새 Runtime 원본 snapshot은 클라이언트에 전송 금지, progress만 인증된 본인에게 투영 |

## 활성화 전 필요한 승인 및 구현
1. 정본에서 길표식 관찰 사실/선행 장면/주인공과 수첩의 관계 승인 확인. 기존 “수첩 기호 일치”, 과거 경로 추정, 세라 발화는 활성화 금지.
2. 실제 main 스토리 저장과 Chapter I/P5 상태 관계는 별도 유지. 구 person.main_story schema1 자동 변환 금지.
3. 승인된 target 정의 + 작은 물리 어댑터에서 InspectionTargets 검사 후 서버가 고정한 scene 이벤트를 submit. 클라이언트가 임의 scene/choice/actor를 지정하는 범용 RPC 금지.
4. 이동 가능한 좌표·우선순위·접근 UI·실제 플레이를 재검증하고, 저장 원자성과 재접속 투영까지 확인한 뒤 production 조립 목록에 추가.

이번 단계는 사용자 P6-D의 '연결할 수 있는지 검토' 범위다. 플레이 가능한 길표식 이관 완료로 보고하지 않는다. 승인 문구가 없는 상태에서 임시 증거나 사실을 생성하지 않았다. P6-C의 차단 검사와 P6-B의 활성/권한 검사는 공통 계약 검증이며 실제 길표식 상호작용 검증이 아니다.
