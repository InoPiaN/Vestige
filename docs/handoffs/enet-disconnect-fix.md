# 동시 접속 종료 ENet 송신 오류 수정
2026-11-24 · codex/save-status-network-qa · 작업 전5035e70. 로컬 커밋만 수행하며 main은0647798 유지.

## 재현과 분석
기존 저장 QA에 --simultaneous를 추가해 세 클라이언트의 종료 신호를 먼저 모두 보내고, 종료 후 모든 인물 offline 상태가 저장되는 것까지 기다렸다. 수정 전 동일한 channel0/max channels0 송신 오류가 서버에서3회 재현됐다. 이전처럼 순차 종료로 조건을 피해 통과 처리하지 않았다.
현재 게임 RPC는 client→server와 server→client뿐이며 플레이어 목록은 world snapshot으로 전달된다. 클라이언트 간 RPC나 전송 peer 목록을 게임 주민 목록으로 사용하는 경로는 확인되지 않았다.
Godot4.5.1 소스의 SceneMultiplayer._del_peer는 server_relay가 켜져 있을 때 다른 접속자에게 종료 패킷을 직접 보낸다. 이 경로는 main.can_send_to_peer를 거치지 않는다. ENet의 peer 목록 제거/종료 신호 순서와 함께 보면, 여러 연결의 채널이 이미 닫힌 시점의 중계가 관찰 오류와 일치한다. 이는 소스·재현에 기반한 원인 판단이며 엔진 네이티브 콜스택을 수집한 결과는 아니다.

## 최소 수정 및 영향
main.start_server에서 multiplayer_peer 연결 전 server_relay=false로 설정했다. 사용하지 않는 클라이언트 간 접속/종료 중계와 RPC 전달을 끈다. 게임의 서버 권한 구조에 맞춘 설정이며 Godot 엔진을 패치하지 않았다.
can_send_to_peer는 기존 모드/인물/peer 목록 조건에 더해 ENet transport 연결 상태, 실제 peer의 활성/CONNECTED 상태, 할당 채널 수를 검사한다. 따라서 저장 상태 알림 등 게임이 직접 보내는 응답도 종료 중 링크를 대상으로 하지 않는다.
생산 코드 변경은 desktop/main.gd의8줄 추가/1줄 삭제다. RPC 함수·인자, 저장v23, 증거/수첩/대화/다른 인물 비공개 규칙, Core 상태 계약은 바꾸지 않았다.
클라이언트의 multiplayer.get_peers()에는 서버1만 남는다. 화면의 다른 플레이어는 기존 world snapshot으로 계속 전달된다. 향후 P2P 기능을 추가한다면 이 정책을 다시 설계해야 하며 중계를 무조건 되켜지 않는다.

## 검사
신규 테스트 옵션: scripts/verify_save_status_network.py --simultaneous 및 --disconnect-pending(전자는 필수). 기존 단위 검사 조건은 제거/완화하지 않았다.
network_save_status.gd에서 서버만 존재하는 전송 topology, 같은 인물의 재접속·증거 보존·대화 세션 초기화를 검사한다. 서버를 유지한 채 재접속하므로 서버 재시작 테스트와 구분한다.

| 최종 실행 | 결과 |
|---|---|
| 저장 복구 후 세 클라이언트 동시 종료1 | PASS |
| 같은 동시 종료 반복2 | PASS |
| 미저장 중 장애 제거 직후 동시 종료 → disconnect checkpoint | PASS |
| 기존 순차 종료 | PASS |
| 위4개 실행 각각의 동일 인물 재접속 | PASS |
| 전체 Godot 규칙 |1072 PASS, 실패0 |
| 기존 제1장 ENet 두 클라이언트·대화 권한·추론·재접속 | PASS |

각 종료 검사에서 모든 인물 offline 저장, v23·단일 증거 유지, 타인 비공개, SCRIPT ERROR/Invalid packet/Unable to send packet 부재를 확인했다. 저장 실패를 의도적으로 주입하므로 해당 저장 실패 로그 자체는 정상 기대값이다. 검증 자료는 docs/architecture/validation/disconnect/에 보존했다.
앞선 baseline FAIL과 수정 후 PASS를 함께 남긴다. 네트워크 경쟁 오류를 모든 네트워크/운영 환경에서 제거했다는 주장은 하지 않는다. 인터넷 지연·패킷 손실·강제 프로세스 종료·서버 재시작 스트레스는 미검증이다. 이번에는 UI가 바뀌지 않아 렌더 검사를 반복하지 않았다.

## 재사용·보존·다음 작업
기존 ENet API, peers actor 매핑, 저장 실패 QA fixture·runner를 확장했다. 기존 별도 worktree의 can_send 아이디어는 참조만 했고 stash나 v24 미커밋 파일을 가져오지 않았다. 사용자 저장/기존 스태시/다른 worktree를 보존했다.
이 동시 종료 이슈는 재현 시나리오 내 수정·검증 완료다. P1 전체 완료는 아니다. 다음은 Core 모듈 저장 배치·서버 재시작 지속성 설계/검증이며, UI 모달·실제 포커스 조작 QA도 남아 있다.

## 확인한 공식 자료
- [Godot4.5 ENetPacketPeer 상태·채널 API](https://docs.godotengine.org/en/4.5/classes/class_enetpacketpeer.html)
- [Godot4.5.1 SceneMultiplayer 접속 중계 구현](https://github.com/godotengine/godot/blob/4.5.1-stable/modules/multiplayer/scene_multiplayer.cpp)
- [Godot4.5.1 ENetMultiplayerPeer 종료 처리](https://github.com/godotengine/godot/blob/4.5.1-stable/modules/enet/enet_multiplayer_peer.cpp)
