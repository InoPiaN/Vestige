# P4 제1장 콘텐츠 연결
기준4f57299,1242 PASS. 브랜치 codex/p4-chapter1-content. 원본 저장/다른 작업트리/스태시 보존, push/main 병합 없음.

## P4-A TESTED
조립 목록3행으로 E06/E07/E13 등록. Core/main/공통 콘텐츠/기존 조사 규칙 변경0. 신규33개, 전체1275 PASS. 기존 테스트의 대상 개수 가정은 최소 개수로 갱신했다. 물리 증거5종이 동일 계약 사용. 로그 ../architecture/validation/p4/a-rules.txt.

## P4-B TESTED
기존 recorded/message 결과에 status를 추가: unregistered/inactive/authority/life_mismatch/unavailable/region/distance/prerequisite/duplicate/recorded. 사용자 문구는 기존 안내를 재사용하며 내부ID·미발견 내용을 넣지 않는다. 기존 증거 어댑터가 성공/중복/선행조건을 분류하고 일반 어댑터가 활성·권한·생애를 분류한다. Core 변경0, 기존 조사규칙 변경0. 공통 타깃 선택은 활성 후보 우선으로 갱신했고, 비활성만 있을 경우 일반 시설/NPC를 방해하지 않도록 main의 후보 선택을 최소 변경했다. 기존 테스트의 비활성 우선 기대값은 최신 사용자 지시에 맞춰 갱신. 신규9, 전체1284 PASS. 비활성 대상과 대장간이 겹치는 합성 UI 경로도 통과. 로그 b-rules.txt.

## P4-C TESTED
content/dialogue_content.gd가 기존 InteractionContent/GameModule 계약을 상속한다. 세션 발급/저장은 main이 계속 소유한다. open은 authority/life/활성을, choose는 actor/token/life/expiry/허용choice를 재검사하며 NPC/지역/거리/증거 선행은 기존 Bridge/Dialogue가 처리한다. chapter1.dialogue 모듈로 기존 NPC 대화 전체를 묶고 E08은 기존 kael_token 선택만 생성한다. 별도 물리 E08 대상 없음.
main의 대화 open/choose RPC에 요청 life를 추가하고 기존 peer 매핑과 대조한다. 기존 서버 세션에 actor_id를 추가했으며 싱글도 발급 당시 생애/선택지에 묶인 로컬 세션을 유지한다. 세션은 저장하지 않는다. 새 서버/클라이언트 함께 갱신 필요. 공통 바인딩은 재사용, Core/기존 Dialogue/증거/Store 변경0. 신규16,전체1300 PASS. 실제 ENet은 P4-D 후 최종 통합 경로에서 검증한다.
