# P7 실제 게임 통합 수동 QA
2026-12-11 갱신. 일반 콘텐츠 QA에서 사용자 실제 플레이 결과를 수신했다. 자동 검사와 사람의 확인 범위를 구분한다.

## 사용자 실제 플레이 보고 — 2026-12-11
- 실행 기준: codex/content-production-handoff@b603344 (실행 코드 P7 c92b230), Godot4.5.1, 일반 콘텐츠 모드(synthetic=false).
- 분리된 QA 경로: `/tmp/vestige-manual-p7-fBrRrAeZ/world.json`. 사용자 저장은 사용하지 않았다.
- 사용자 원문: “기능은 이상없이 잘 작동하는 거 같아”.
- 판정: 사용자가 확인한 기능에서 문제 미보고. 안내한 이동/접근/대화/E조사/N수첩의 개별 수행 여부는 별도 체크리스트로 받지 않았으므로 각 항목을 일괄 PASS 처리하지 않는다.
- 저장 후 재실행, 합성 스토리 전체 흐름, P5 전체 에피소드, 멀티 사람 QA는 확인되지 않았다. 이전 NOT_RUN 기록은 당시 상태이며 이번 일반 플레이 보고로 모두 완료 처리하지 않는다.
- 발견 문제 수정 없음. 코드/사용자 저장 변경 없음. 자동1572 PASS는 기존 결과이며 이번에는 다시 실행하지 않았다.
- 이 보고는 원격 push 승인으로 해석하지 않는다. 백업 승인 대기/main 병합 없음.

## 일반 게임 연결 확인
아래 명령은 새 QA 디렉터리만 사용하며 사용자 저장을 읽거나 복사하지 않는다.
```sh
cd /Users/junheejang/Documents/Vestige/worktrees/core-modular-architecture
qa_dir=$(mktemp -d /tmp/vestige-manual-p7-XXXXXX)
mkdir -p "$qa_dir/home" "$qa_dir/data" "$qa_dir/config" "$qa_dir/cache"
echo "$qa_dir"
env HOME="$qa_dir/home" XDG_DATA_HOME="$qa_dir/data" XDG_CONFIG_HOME="$qa_dir/config" XDG_CACHE_HOME="$qa_dir/cache" \
  /Users/junheejang/Documents/Vestige/.tools/godot/Godot.app/Contents/MacOS/Godot \
  --path desktop --log-file "$qa_dir/play.log" --script res://tests/manual_story_qa.gd \
  -- --qa-dir="$qa_dir"
```
1. 이동/충돌/접근, E 조사/T 대화와 E 대화 fallback 유지 확인.
2. N의 기존 제1장 수첩과 자료 보존 의뢰 안내 유지. 아래 '이야기 진행'은 현재 '안내할 수 있는 이야기가 없습니다'여야 한다. 실제 메인 장면 승인 매핑이 없기 때문이다.
3. E01 이렌 집 입구(16,7), 예배당 및 카엘/세라 대화, 증거 보드, P5 의뢰가 이전처럼 동작하는지 확인. 메인 장면으로 승격되면 안 된다.
4. 채집·전투·제작·저장 종료 후 재실행 확인. 같은 qa_dir로 마지막 env 명령을 다시 실행한다.
5. 메뉴의 '개발 서버 접속'은 Godot 에디터 실행용이다. exported 제품은 완료 권한 확인 전 거절한다. 제품용 실제 엔딩/허브는 아직 없다.

## 합성 스토리 연결 확인 (정본 아님)
일반 월드와 섞지 말고 **새 qa_dir**를 생성한 뒤 위 env 명령 마지막에 `--synthetic`을 추가한다. 창 제목이 '합성 이야기'인지 확인한다. 이 옵션은 tests 전용 실행기에서만 동작하며 일반 게임에는 없다.

1. N에 '테스트 이야기 / 일기를 확인하세요' 표시. 기술 ID나 이후 재열람 목표가 먼저 보이면 FAIL.
2. 이렌 집(16,7) E 조사 → N에 '완료 · 일기 확인'과 다음 검토 목표 표시. 반복 E로 완료 중복 금지.
3. 기존 늑대/증거 조건에 따라 E06 획득 후 카엘 진술을 확인한다. 합성 optional 장면만 완료하며 정본 진술의 의미는 바꾸지 않는다.
4. 기존 E05/E07 획득 후 N 보드에서 조합. 합성 마지막 장면 목표가 자료 재열람으로 전환되는지 확인.
5. [P5 QA](MANUAL_QA_P5.md)의 의뢰→목록→발견→보고→허가→원본 이관→세라 입회 재열람까지 수행. 합성 이야기 완료 표시 확인. 이것은 ACT I/게임 엔딩이 아니다.
6. 정상 종료 후 같은 합성 QA 경로로 재실행. 증거와 이야기 완료가 함께 유지되어야 한다. 다른 새 생애에는 자동 승계되지 않아야 한다.

저장 실패/위조 RPC/네트워크 상태 격리는 자동 검사 대상이다. 사람 QA에서는 OS 권한/실제 사용자 저장을 임의 변경하지 않는다. 자동 검사 결과를 사람이 실행한 PASS로 옮기지 않는다.

기록 양식: 커밋, 일반/합성 모드, OS, QA 경로, 단계, 기대/실제, PASS/FAIL/BLOCKED, 화면·로그. 사적인 회상 본문은 일반 버그 로그에 복사하지 않는다.
