# P5 신규 에피소드 수동 QA
2026-12-04. P4 사용자의 QA 종료 보고와 구분: **P5 사람의 실제 플레이 NOT_RUN**. 자동 UI/실제 렌더 캡처는 대체 증거가 아니다.

## 격리 실행
```sh
cd /Users/junheejang/Documents/Vestige/worktrees/core-modular-architecture
qa_dir=$(mktemp -d /tmp/vestige-manual-p5-XXXXXX)
mkdir -p "$qa_dir/home" "$qa_dir/data" "$qa_dir/config" "$qa_dir/cache"
echo "$qa_dir"
env HOME="$qa_dir/home" XDG_DATA_HOME="$qa_dir/data" XDG_CONFIG_HOME="$qa_dir/config" XDG_CACHE_HOME="$qa_dir/cache" \
  /Users/junheejang/Documents/Vestige/.tools/godot/Godot.app/Contents/MacOS/Godot \
  --path desktop --script res://tests/manual_chapter1_qa.gd \
  --log-file "$qa_dir/play.log" -- --qa-dir="$qa_dir"
```
재개는 동일 qa_dir로 마지막 env 명령만 실행한다. 실제 사용자 저장 복사 금지. 기존 앱 실행본은 이 소스 실행과 별개다.

## 재현 순서 / 전 항목 NOT_RUN
1. N에 세라에게 의뢰를 받으라는 안내가 나오는지 확인. 세라12,4.5로 걸어가 T→빈집 자료 보존 의뢰→정식 의뢰 수락. 기존 E 대화 fallback은 유지한다.
2. 지도 상단 관리 중인 빈집17,4 표식으로 이동(기존 이렌 집16,7과 별개). E→출입 허가 확인→자료 목록 작성→탁본 확인. 목록에는 새로 창작된 세계관 물품이 없어야 한다. 별도 새 QA 월드에서 미의뢰 접근 시 조사 선택지 차단 확인.
3. 브란7,7.5에서 T→자료 보존 의뢰→회상 확인. draft 표시·공개 조건 확인. 원본을 무단 반출한 것으로 표현하지 않는지 확인.
4. 세라에게 돌아가 공유/비공유 중 선택 후 목록 보고. 별도 QA에서는 회상 없이 보고, 회상 후 비공유 보고도 확인. 모두 동일 의뢰 완료, 공유했을 때만 짧은 멈춤/행동 초안 차이. 대사가 비기록 이유를 설명하지 않아야 한다.
5. 세라의 공식 서면 반출 허가 확인→빈집 E에서 원본 이관. 허가 없는 이관 선택지/요청은 차단. 공식 주체의 기관명·구성원은 나오지 않는다.
6. 세라에게 입회 재열람 요청→가장자리 물리 특징 관찰. 손상 원인/행위자/정확한 시점·결말은 드러나지 않아야 한다. 관찰 완료만 N 진행에 반영하고 새 증거 ID/손상 본문 기록은 생성하지 않는다.
7. 같은 버튼 반복, 종료·재실행: 원본 중복 없음, 단계/이력 유지, 재열람 세션은 재발급. 다른 생애는 진행을 자동 상속하지 않는다.
8. 정상 종료 후 같은 실행 명령 뒤 `--disable=provisional.storm_records`를 붙여 실행. 기존 진행은 남고 새 요청은 차단. 옵션 제거 후 복원 확인.
9. E01/E05~E13, 카엘E08, 보드I03/I04/I07, 채집·전투·제작·기존 집 충돌을 함께 확인.

기록 양식: 실행 커밋/OS/Godot/QA 경로, 단계, 기대·실제, PASS/FAIL/BLOCKED, 화면·로그 경로. 회상 본문을 일반 오류 로그/게임 일지에 붙이지 않는다. 신규 멀티의 사람 QA는 별도 수행하며 자동 ENet의 fixture 위치 이동을 직접 걸은 것으로 보고하지 않는다.
