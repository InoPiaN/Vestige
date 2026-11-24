# 병합 및 저장 상태 네트워크/렌더 QA
2026-11-24.

## 완료 브랜치 병합
사용자 병합 지시에 따라 main@8b1f152와 feature/core-modular-architecture@1329d6b를 비교했다. main만의 변경0개, 작업 브랜치에119개 커밋이 누적되어 있었다. 별도 codex/core-integration-merge에서 --no-ff 병합했고 충돌 없이0647798을 만들었다. 트리 내용은1329d6b와 동일하다.
Godot1072 PASS, 웹7 PASS, ENet 두 클라이언트/재접속 PASS 확인 후 feature 원격을1329d6b로 갱신하고 main을0647798로 정상 push했다. 강제 push/브랜치 삭제/미커밋 stash 적용 없음. main은0.3.1 초기 기준에서 누적 게임·조사·Core 변경을 함께 받았으며, 전체 게임/Steam 출시 완료를 의미하지 않는다.
후속 브랜치: codex/save-status-network-qa. 같은 worktree에서 작업하며 다른 worktree와 root 체크아웃은 변경하지 않았다.

## 신규 네트워크 검증
scripts/verify_save_status_network.py와 desktop/tests/network_save_status.gd를 추가했다. 합성 v23 fixture, 실제 ENet server, 두 클라이언트 및 후발 접속자 총3개를 실행한다.
서버 시작/두 접속 확인 후 .tmp 디렉터리 장애를 주입하고 조사 명령의 저장 호출을 유발한다. 두 클라이언트의 실패 메시지 수신과 primary bytes 불변을 확인한다. 세 번째 클라이언트는 pending 중 접속해 안내를 받는다. 장애 제거 후 기존10초 autosave가 복구하고 세 접속자에게 복구 메시지를 전달한다. 한 사람의 사전 기록 증거가 한 개로 유지되고 타인에게 공개되지 않으며 저장 v23이 유지됨을 확인했다.
최종 순차 종료 실행 PASS, SCRIPT ERROR/Invalid packet/Unable to send packet 없음. 초기 fixture는 접속 전 NPC 생활 이동으로 조사 거리 조건이 달라졌다. 따라서 기록 소유권을 미리 준비한 fixture로 수정했다. 이 검사는 새로운 증거 획득 성공을 검증하지 않는다. 실패 후 신규 증거 보존·재시도는 기존 단위/통합 검사로 검증했다.

## 발견된 미해결 문제
첫 실행에서 클라이언트들이 동시에 종료될 때 서버 로그에 `Unable to send packet on channel 0, max channels: 0`가 한 차례 발생했다. 해당 로그를 save-status-concurrent-disconnect.txt에 보존했다. 후속 순차 종료 검증 PASS는 이 경쟁 조건의 해결 증거가 아니다. 기존 can_send_to_peer의 목록 검사만으로 종료 중 ENet 채널 상태를 보장하지 못할 수 있다. **다음 우선 작업은 동시 disconnect 재현/송신 경로 안전성 검사**다. 이번 QA에서 생산 코드에 임의의 네트워크 수정은 넣지 않았다.

## 실제 렌더 QA
scripts/render_save_status.gd를 실제 Godot OpenGL Compatibility/Apple M2 렌더러로 실행했다(헤드리스 아님). 1280x800 SubViewport에 실제 UI를 구성하고 저장 실패/버튼 Signal 재시도/복구 두 상태를 캡처했다. pending과 recovered PNG를 직접 확인했다.
하단 안내와 오른쪽 하단 버튼의 문구가 읽히고 서로 겹치지 않으며, 복구 후 둘 다 사라지고 저장 완료 메시지가 보인다. 지도 하단 일부를 덮는 임시 실패 UI 배치다. 이것은 자동 렌더·Signal 검증이며 실제 마우스 클릭/다른 해상도/모달과의 포커스 검사는 미실행이다.
이미지: artifacts/art/save-status-pending.png, save-status-recovered.png.

## 변경 범위/후속
신규 QA GDScript2개, Python harness1개, 검증 로그·이미지·문서. 게임 저장/Core/네트워크 생산 코드 변경 없음. 이번 후속 브랜치 변경은 로컬 커밋이며 main 병합 내용과 구분한다.
다음: 동시 접속 종료 송신 오류 → 실제 모달/포커스 QA → 모듈 저장 배치·서버 재시작 지속성. P1 전체는 여전히 진행 중이다.
