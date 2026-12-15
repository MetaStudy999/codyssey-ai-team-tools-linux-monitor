# 2026-12-16 통합 개선 격리 시험

기준 커밋: 543b5d87959b5e8393d955706219f5fa8ca74c2d.
환경: ChatGPT 격리 실행 환경 Debian GNU/Linux 13, Linux x86_64, Bash 5.2.37.
이 환경은 사용자 PC, Ubuntu 실습 VM 또는 실제 앱 운영 서버가 아니다. 기존 VM 실측은 [verification.md](verification.md)에 보존한다.

## 시험 명령과 실제 결과

| 명령 | 결과 |
|---|---|
| 기준 버전의 `bash tests/monitor-test.sh` | 8 PASS, 종료 0 |
| 개선 후보의 `bash -n` (bin/*.sh, tests/*.sh) | 통과, 실제 스크립트 실행과 구분 |
| 개선 후보의 `bash tests/monitor-test.sh` | 8 PASS, 종료 0 |
| 개선 후보의 `bash tests/improvement-test.sh` | 6 PASS, 종료 0 |

기존 시험은 주소/PID 식별, 임계값 경계, UFW 모의 출력, 실제 임시 파일 누적·권한·회전·10개 보존·동시 추가·링크 거부를 확인했다.

신규 시험의 실제 PASS 출력:

```text
PASS default and alternate absolute AGENT_HOME contract
PASS contradictory settings rejected
PASS warning forwarding and success status (fixture)
PASS failure forwarding and exit 1 preserved (fixture)
PASS measurement failure exit 2 preserved (fixture)
PASS unavailable logger does not mask monitor failure (fixture)
```

설정 검사에서는 기본 및 대체 절대 앱 경로와 포트·로그·키·업로드·임계값 충돌을 확인했다. 첫 신규 시험은 가짜 관제 스크립트와 모의 logger를 사용했다. 실제 저널 전달은 아래 후속 GitHub 시험에서 확인했다.

## GitHub Actions 원격 시험

- 시험 대상 커밋: 85902209e3bdf3302ea7029b7e8b8405e62e3a30
- [워크플로 실행 49580758108](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/actions/runs/49580758108), GitHub 호스팅 Ubuntu 24.04 설정, 작업 bash-tests: completed / success.
- 확인된 단계: Bash syntax, Existing monitor tests, Configuration and diagnostic tests 모두 success. 실제 앱 또는 사용자 VM을 건드리지 않는 격리 시험이다.
- 이 검증 기록의 후속 커밋은 문서만 바꾸며 시험한 코드·워크플로는 동일하다.

## KP10 후속 실제 시스템 로그 검증

- 시험 대상 커밋: fd39764823d9fa361997f0863f106b02fb8a2853
- [GitHub Actions #2](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/actions/runs/49628682047), 작업 [bash-tests](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/actions/runs/49628682047/job/152843445137).
- GitHub 호스팅 일회용 Ubuntu 24.04에서 기존 8개 + 개선 6개 + 실제 journal 시험 2개 PASS 출력, 작업 성공.
- 신규 [diagnostic-journal-test.sh](../../tests/diagnostic-journal-test.sh)는 임시 관제 스크립트로 경고/오류 및 exit 1을 발생시킨다. 실제 logger를 실행하고 해당 고유 시험 식별자가 포함된 두 메시지를 journalctl에서 확인한다. sudo는 읽기 전용 journal 조회에만 사용한다.
- 실제 작업 로그의 출력 (2026-12-15 19:33:44 UTC, 한국시간 2026-12-16 04:33:44):

```text
PASS actual logger invoked; monitor exit 1 preserved
PASS actual journal contains the unique warning and error
```

제공 앱·사용자 VM 실행을 뜻하지 않는다. 임시 실행기에서만 수행했고 기존 cron·관제 소스·설치 경로·운영 데이터는 변경하지 않았다. [최종 사용자 인수 절차](../evaluation/final-handoff.md)에 남은 사용자 재현과 설명·시연을 정리했다.

## 검증 범위 밖

- 실제 제공 앱/SSH/UFW/ACL/cron 재시험 및 사용자 VM에서의 새 도구 설치: 미실시.
- ShellCheck: 해당 환경에 설치되지 않았으며 시스템 전역 설치를 하지 않았다.
- 실제 운영 데이터, 설정, 로그 삭제·변경 없음. 공식 평가 19문항의 기존 상태와 사용자 직접 수행 미확인 상태 유지.

## main 병합과 병합 후 시험

- [PR #2](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/pull/2) 병합 완료. 개발 브랜치와 병합 결과 전체 파일 트리 SHA가 일치함(2282752984a0a56e24f72ffb805c2265f6f23575).
- 병합 커밋: [5982fab724bd5efa9c358655f85e775d3810d7fe](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/commit/5982fab724bd5efa9c358655f85e775d3810d7fe).
- [main CI #4 / 실행 49631987702](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/actions/runs/49631987702), 작업 [152855301936](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/actions/runs/49631987702/job/152855301936): completed / success. 작업 로그에서 PASS 줄 16개를 확인했다(기존 8, 개선 6, 실제 journal 2).
- 해당 작업의 마지막 PASS 시각: 2026-12-15 19:49:56 UTC (한국시간 2026-12-16 04:49:56).
- 사용자 VM·학습자 발표·공식 제출 및 채점은 미검증 상태를 유지한다. [최종 제출용 수행 내역서](../submission/final-report.md).
