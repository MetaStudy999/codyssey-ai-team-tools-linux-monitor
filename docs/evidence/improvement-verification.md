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

설정 검사에서는 기본 및 대체 절대 앱 경로와 포트·로그·키·업로드·임계값 충돌을 확인했다. 진단 도구는 가짜 관제 스크립트와 모의 logger를 사용했다. 실제 저널 전달을 검증한 것은 아니다.

## GitHub Actions 원격 시험

- 시험 대상 커밋: 85902209e3bdf3302ea7029b7e8b8405e62e3a30
- [워크플로 실행 49580758108](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/actions/runs/49580758108), GitHub 호스팅 Ubuntu 24.04 설정, 작업 bash-tests: completed / success.
- 확인된 단계: Bash syntax, Existing monitor tests, Configuration and diagnostic tests 모두 success. 실제 앱 또는 사용자 VM을 건드리지 않는 격리 시험이다.
- 이 검증 기록의 후속 커밋은 문서만 바꾸며 시험한 코드·워크플로는 동일하다.

## 검증 범위 밖

- 실제 제공 앱/SSH/UFW/ACL/cron 재시험 및 사용자 VM에서의 새 도구 설치: 미실시.
- ShellCheck: 해당 환경에 설치되지 않았으며 시스템 전역 설치를 하지 않았다.
- 실제 운영 데이터, 설정, 로그 삭제·변경 없음. 공식 평가 19문항의 기존 상태와 사용자 직접 수행 미확인 상태 유지.
