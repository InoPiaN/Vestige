# P4 제1장 콘텐츠 연결
기준4f57299,1242 PASS. 브랜치 codex/p4-chapter1-content. 원본 저장/다른 작업트리/스태시 보존, push/main 병합 없음.

## P4-A TESTED
조립 목록3행으로 E06/E07/E13 등록. Core/main/공통 콘텐츠/기존 조사 규칙 변경0. 신규33개, 전체1275 PASS. 기존 테스트의 대상 개수 가정은 최소 개수로 갱신했다. 물리 증거5종이 동일 계약 사용. 로그 ../architecture/validation/p4/a-rules.txt.

## P4-B TESTED
기존 recorded/message 결과에 status를 추가: unregistered/inactive/authority/life_mismatch/unavailable/region/distance/prerequisite/duplicate/recorded. 사용자 문구는 기존 안내를 재사용하며 내부ID·미발견 내용을 넣지 않는다. 기존 증거 어댑터가 성공/중복/선행조건을 분류하고 일반 어댑터가 활성·권한·생애를 분류한다. Core 변경0, 기존 조사규칙 변경0. 공통 타깃 선택은 활성 후보 우선으로 갱신했고, 비활성만 있을 경우 일반 시설/NPC를 방해하지 않도록 main의 후보 선택을 최소 변경했다. 기존 테스트의 비활성 우선 기대값은 최신 사용자 지시에 맞춰 갱신. 신규9, 전체1284 PASS. 비활성 대상과 대장간이 겹치는 합성 UI 경로도 통과. 로그 b-rules.txt.

## P4-C TESTED
content/dialogue_content.gd가 기존 InteractionContent/GameModule 계약을 상속한다. 세션 발급/저장은 main이 계속 소유한다. open은 authority/life/활성을, choose는 actor/token/life/expiry/허용choice를 재검사하며 NPC/지역/거리/증거 선행은 기존 Bridge/Dialogue가 처리한다. chapter1.dialogue 모듈로 기존 NPC 대화 전체를 묶고 E08은 기존 kael_token 선택만 생성한다. 별도 물리 E08 대상 없음.
main의 대화 open/choose RPC에 요청 life를 추가하고 기존 peer 매핑과 대조한다. 기존 서버 세션에 actor_id를 추가했으며 싱글도 발급 당시 생애/선택지에 묶인 로컬 세션을 유지한다. 세션은 저장하지 않는다. 새 서버/클라이언트 함께 갱신 필요. 공통 바인딩은 재사용, Core/기존 Dialogue/증거/Store 변경0. 신규16,전체1300 PASS. 실제 ENet은 P4-D 후 최종 통합 경로에서 검증한다.

## P4-D TESTED
inference_content가 공통 활성/authority/life 검사를 담당하고 chapter1_inference_content가 기존 Bridge.reconstruct를 호출한다. main의 기존 보드/요청ID/속도제한/UI를 유지하며 reconstruct RPC에도 요청 생애를 추가했다. private 평가 helper의 로컬 호출 호환은 유지하되 네트워크 wrapper는 빈 생애를 거절한다.
세라 review는 기존 Dialogue 규칙에 위임한다. Dialogue와 Inference는 optional capability 연결로 일반 대화를 계속 허용하면서 추론 비활성 시 verify 선택지를 숨기고 열린 세션의 선택도 차단한다. Runtime 필수 dependency로 묶지 않았다. 등록 목록에 두 역할을 명시하고 shared registry/runtime은 재사용했다.
신규20,전체1320 PASS. P4 총 신규78=33+9+16+20. 기존1242 검사와 구분. E08 및 I03/I04/I07 실제 두 클라이언트 ENet, 타인 비공개/위조 세션/이전 생애 거부/중복/재접속 PASS. 기존 물리 생애 전환 ENet도 최종 코드에서 PASS. I01/I02/I05/I06/identity/결말 잠금 유지. Core/기존 규칙/WorldStore 변경0. main과 공통 연결 계층은 기존 물리 어댑터만으로 세션/조합 계약을 표현할 수 없어 필요한 최소 유형 경계를 추가했다.

## P4-E IMPLEMENTED
CONTENT_AUTHORING_GUIDE.md에 물리/대화/추론3유형의 기존 ID 예제, 등록 파일과 순서, 상태 소유, 권한·세션·저장·오류, 필수 테스트를 정리했다. 실제 새 장/새 NPC의 자동 라우팅은 완성됐다고 주장하지 않으며 명시적 composition 역할 연결이 필요한 한계를 포함했다. 문서 추가 단계라 테스트 수는 증가하지 않는다.

## P4-F IMPLEMENTED / 수동 QA NOT_RUN (2026-12-04)
MANUAL_QA_CHAPTER1.md에 이동/E/T/N/증거 보드/세라/비활성/저장 재개/채집·전투·제작 재현 절차와 빈 결과표를 작성했다. 테스트 전용 manual_chapter1_qa.gd는 /tmp/vestige-manual-*의 world.json만 사용하고 일반 시작 저장 경로를 열지 않는다. 선택적 --disable은 알려진 모듈만 허용하며 일반 게임 장면에는 연결되지 않는다.
별도 헤드리스 smoke3건: 새 QA 월드 READY, 동일 경로 비활성 재실행 READY, 허용되지 않은 경로 종료1/NO_READY. 이3건은 규칙1320에 합산하지 않는다. macOS sandbox CA 조회 경고가 로그에 있으나 스크립트 오류는 없고 기대 종료/READY를 확인했다. 실제 사람의 플레이·시각 품질은 NOT_RUN이다.

## 최종 변경과 한계
P4-A cf9b1ef, B f37a37b, C 62c0d7c, D 8a64893, E 58367c6, F는 이 기록을 포함한 커밋. 별도 단계별 로그/커밋 유지.
Core, 원본 Chapter1 조사/대화/추론 규칙, v23 WorldStore 변경0. main은 비활성 우선순위·세션 발급/라우팅·요청 생애·보드 어댑터 연결에 필요한 부분만 바꿨다. 공통 계층에는 DialogueContent/InferenceContent 유형 경계 및 피드백을 추가했다. 물리3종 추가 자체는 조립 목록만 변경했다.
기존 NPC/장에 대한 콘텐츠 연결은 완료했으나 새 장/새 대화 역할을 main 변경 없이 자동 추가하는 시스템까지 완성된 것은 아니다. 명시적 조립 역할 연결은 필요하다. 비활성 NPC 대화의 일부 거절은 빈 응답/창 미개방 방식이며 전용 실패 안내 UX는 개선 후보다. 계정/Steam 인증과 일반 명령 전체의 생애 권한은 별도 과제다. RPC가 변경됐으므로 갱신된 서버·클라이언트를 함께 사용한다.
사용자 저장/다른 worktree/스태시 보존. 미확정 스토리/메인ACT I 병합/결말 해금/유료API/빌드/원격push/main 병합 없음.
