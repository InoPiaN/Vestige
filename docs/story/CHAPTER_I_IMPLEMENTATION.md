# Chapter I 「마지막 약속」 — 구현 대응표
2026-12-03 main 소스 및 handoff 문서 기준 정적 확인. 새 코드 변경/실행 검증 없음.

## 증거 (기존 논리 ID)
| ID | 코드 ID | 관찰 또는 진술 | 제한 |
|---|---|---|---|
| E01 | last_promise | 이렌 일기에 해 질 무렵 예배당 약속 | 상대·실제 만남 미상 |
| E05 | chapel_traces | 석판 문양 손상, 긁힘, 겹친 눌린 흔적 | 원인·시점 미상 |
| E06 | kael_token | 마모된 글자와 균열이 있는 금속 표식 | 발견만으로 소유자·책임 미상 |
| E07 | device_log | 수동 가동 및 비정상 진동 기록, 일부 훼손 | 조작자·이렌 최후 미상 |
| E08 | kael_statement | 표식 소유 및 예배당 방문을 인정, 작동 여부 모른다고 진술 | 독립 물증 아님 |
| E13 | device_key | 연결부의 부러진 도구 조각, 맞물리는 홈 | 제작자·사용자 미상 |

## 추론 조건 (chapter1_rules.gd)
| 추론 | 필요한 증거 | 제한 |
|---|---|---|
| I01 | E01+E04 | E04 미등록 |
| I02 | E03+E05 | E03 미등록 |
| I03 | E05+E07 | 봉인 손상과 작동 기록 관계 검토 |
| I04 | E06+E08 | 카엘의 방문 및 진술 검토 |
| I05 | E07+E09+E10, identity_confirmed | 추가 자료 미등록 |
| I06 | E06+E07+E08+E13+E11 | E11 미등록, 책임 단정 금지 |
| I07 | E07+E13 | 도구 파편과 기록판 관계 검토 |

현행 보드는 I03/I04/I07 두 증거 조합만 지원한다. I05/I06 미해금. identity_confirmed는 I05와 결말 해금에 필요하며 I06 자체는 해당 증거 보유 여부만 검사한다. resolve 조건: identity_confirmed 및 I03/I05/I06 verified. public/archive/testimony 중 하나만 선택 가능; 이후 브란 작별과 다음 장 편지 상태를 설정하는 규칙이 존재한다. 실제 플레이 결말 완성을 의미하지 않는다.

## 모듈 경계
- ../../desktop/story/chapter1_rules.gd — 개인 생애 상태, 추론, 선택, 관계
- ../../desktop/story/chapter1_investigation.gd — 증거 출처, 발견 순서/시각, 사실/추정 구분
- ../../desktop/story/chapter1_dialogue.gd — 브란·세라·카엘 대화 및 세라 검토
- ../../desktop/story/evidence_board_rules.gd 및 evidence_board_panel.gd — 제한적 조합과 UI
- ../../desktop/story/chapter1_bridge.gd, chapter1_interaction_adapter.gd, chapter1_save_contract.gd — 통합 경계
- 기존 ../../desktop/investigation.gd — 별개 사망·유품 조사, 덮어쓰기 금지.

E 조사, N 수첩; 개인 story 데이터 및 서버 권위, 거리/지역/생애/세션 검증, 중복 방지, 타인에게 비공개. 실제 사용자 저장으로 테스트하지 않는다. Core가 특정 콘텐츠 ID에 의존하지 않도록 한다.

## 관련 이력
../handoffs/chapter1-safe-module-port.md, ../handoffs/chapter1-evidence-board-integration.md, ../handoffs/chapter1-story-save-validation.md, ../handoffs/chapter1-p1i-macos-input-report.md. 각 문서의 검증 범위와 브랜치를 구분한다. 본 문서 추가는 테스트 성공 또는 신규 기능 구현을 의미하지 않는다.
