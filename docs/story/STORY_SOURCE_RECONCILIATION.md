# 스토리 출처·충돌·누락 대응표 (2026-12-03)
상태: 근거 대조 1차. 원문 미복원은 철회가 아니다.

## 출처 목록 (고정 커밋)
| 출처 | 커밋 | 문서 | 권위 |
|---|---|---|---|
| 초기 콘셉트 | b296969addb6eece2b8477a04cf3e980de8197a4 | docs/STORY_CONCEPT.md | 방향 합의만, 시대·세력·사건 가설 미확정 |
| 인물 설정 | ad81304aceacdb8e0808bcbee8859e7926408b73 | docs/story/CHAPTER1_CHARACTER_BIBLE_DRAFT.md, CHAPTER1_CHARACTER_KNOWLEDGE_TREE_DRAFT.md, CHAPTER1_BRAN_IRENE_SCENES_DRAFT.md, CHAPTER1_BRAN_IRENE_STORM_SCENE_DRAFT.md | 명시 승인 DEC-01/02/A~AC와 미승인 연출 구분 |
| 제1장 기반 | d0b137fda2cab9a1be82a7a85c239c08fae70236 | docs/CHAPTER1_STORY_FOUNDATION.md | 경로 식별, 본문 추가 대조 필요 |
| 메인 상태 계약 | 59544aae39b67b8dc3fb4f95a334d4b29064199a | docs/main-story-foundation-phase0.md, desktop/story/main_story_contract.gd | v2.8/v3.0 기반 인계 문서 및 구현 계약 |
| 메인 디렉터 | 3eba79df67fab2550a7f599075064377b31617a7 | desktop/story/main_story_director.gd | 경로 식별, 본문 추가 대조 필요 |
| ACT I 기반 | 961c7f1907c4780f3393c41c50c9f66bbc790af6 | docs/main-story-act1-foundation.md | 구현 범위 |
| 길표식 | 9235e4a567e6821ab5c234279ac40879cced50c3 | docs/main-story-waymarker-p1-3.md, desktop/story/main_story_act1_content.gd | 코드/인계 근거, 정본 자체 아님 |
| 최초 복원본 | 4a8bb6c9b8b0a9d884522d216150915ad45effaf | docs/story/ | 부분 복원 |
| 2026-11-24 대화 | MS-01~12 승인 및 통합 v3.1 생성 이력 | 원문 미확보 | 일부 대화 요약 확보 |
| 2026-12-03 Codex 보고 | 사용자 전달 내용 | DEC-02AW 인용 및 차이 보고 | 원래 승인 문맥 추가 확인 필요 |

## 차이 대응
| 항목 | 확인 근거 | 처리 |
|---|---|---|
| 이렌·브란 관계 | DEC-02 C 승인 | 가까운 친구, 신념 갈등 복원 |
| DEC-02B~Y | 인물 설정집의 승인 표시 | 의미 복원 완료 |
| DEC-02AD~AW | AD는 질문만 존재, AW는 Codex 보고 인용 | 원문 대기; 미승인으로 단정하지 않음 |
| 제1장 이렌과 메인 ACT I | 초기 콘셉트는 이렌 제1장, 11/24 인계는 별개 legacy라고 명시 | 구현 네임스페이스 격리 유지; 최신 원문으로 서사 관계 최종 확인 |
| 이렌의 생사/카엘 책임 | 초기 가설에는 사망과 조작; 후기 명시 미확정 | 가설 승격 금지 |
| 길표식 | 인계: 메인 서사의 시작; 코드: 수첩 기호 일치 관찰 | 기존 코드 보존, 관찰 문구 정본 승격 보류 |
| 세라 | 사고 후 처음 만난 독립 기록 보존 담당자; 기존 제1장 서재 관리인 | 사고 전 동료로 묘사 금지; 동일 인물 타임라인의 구체 연결 보류 |
| 사고와 이름 | 인계: 역사적 이름과 현재 선택 이름 분리; 약 2년 간격, 리안 사망 경위 및 이름 리터럴 미확정 | 분리 계약 보존, 세부 미확정 |
| ACT IV~V | 11/24 대화 요약 및 phase0: 아르덴 결정과 독립적인 시설 안정화 | 공통 진행 원칙 복원; 상세 사건·경로·대사 보류 |
| 아르덴/서명 선택 | 코드 cooperate/part/oppose, current/both/unsigned | 슬롯 보존; 상세 결말 및 인물 운명 승인 근거 아님 |
| 생애/멀티 | 초기 콘셉트: 세계 내 기록 발견, 자동 지식 승계 없음; phase0: 동일 캐릭터 싱글→멀티 연속성 지향 | 사망 전후 계약 미해결; 재화/캐릭터 직접 이전 승인 아님 |
| 마을 명칭 | 잿빛/잿불 혼재 | 코드 지명 보존, 공식 대응 미정 |
| I06 | chapter1_rules.gd | 증거 보유 조건만; identity_confirmed는 I05와 resolve에 적용 |
| MS-01~12 및 22장면 | 승인/문서 생성 이력만 | 원문 복원 필요 |

## 다음 자료 확보
AD~AW의 대화 원문, 통합정리 v3.1 원본, 메인 스토리 후속 결정. 초안과 구현 슬롯을 이용해 누락된 원문을 만들어내지 않는다.
