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

## 검증 범위 밖

- 새 CI 구성의 GitHub 실행 결과: 원격 워크플로 실행 후 별도 확인.
- 실제 제공 앱/SSH/UFW/ACL/cron 재시험 및 사용자 VM에서의 새 도구 설치: 미실시.
- ShellCheck: 해당 환경에 설치되지 않았으며 시스템 전역 설치를 하지 않았다.
- 실제 운영 데이터, 설정, 로그 삭제·변경 없음. 공식 평가 19문항의 기존 상태와 사용자 직접 수행 미확인 상태 유지.
