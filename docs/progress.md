# B4-1 진행 관리

- 기준: 2026-12-12 문서 표준화 V1.3.0. [미션](mission.md) · [평가 원문](evaluation/criteria.md) · [추적표](evaluation/traceability.md) · [README](../README.md).
- 과거 14장 고정 조건 취소, 신규 12장으로 재설계. 공식 미션·평가 원문 및 백업 보존. 제공 ZIP 존재; 파일/앱 실행 미검증. 문서 완료와 실제 기능·학습자 이해도는 별개.

| 단계 | 상태 | 근거 |
|---|---|---|
| 01 미션 원문 분석 | DONE | 제공 원문 확보 |
| 02 공식 평가 분석 | DONE | 19개 원문·ID 유지 |
| 03 평가 대응 사전 설계 | DONE | 19개 답변·근거·재현·심화 초안, 실제 시험 미실시 |
| 04 학습 목차 검토 및 연결 | DONE | 현행 12장 및 문항별 연결 |
| 05 장별 따라하기 교안 | COMPLETE | 현행 12장 중 제1~12장 작성 완료 (12/12); 기존 자료 유지 |
| 06 장별 실습 및 개발 | IN_PROGRESS | 실습 문서 12/12 유지. 관제 스크립트와 매분 cron 등록용 일정 구현. 실습 VM의 보안·계정·자동 실행 미적용 |
| 07 실제 검증 및 근거 확보 | IN_PROGRESS | 제공 앱과 현행 관제 코드를 격리 Linux에서 실행. 시험 환경과 결과는 아래 수행 기록 참조 |
| 08 평가 대응 자료 최종 완성 | IN_PROGRESS | 공식 19개 중 실행 근거 PASS 4개, 나머지 15개 NOT_VERIFIED. 사용자 재현·숙달·시연은 전 항목 미확인 |
| 09 발표 및 포트폴리오 제작 | TODO | 미작성 |
| 10 독립 모의 평가 및 최종 인수 | TODO | 사용자 수행 미실시 |

## 문서 표준화
초기 표준화 6종 반영 후 사용자 요청에 따라 AGENTS/README_TEMPLATE/README/mission-profile/progress 5종 갱신. 추적표·공식 원문·백업 유지. 구현·배포·실습은 이번 범위 아님. 다음 작업은 승인된 장별 교안 또는 요청 범위만 수행한다.

## 이전 이력
[표준화 전 진행 기록](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/blob/654b8d08c96e9ced1a44a528450f2635836d1b8a/docs/progress.md). [기존 자료](../backup/).

## 평가 우선 적용
[평가 현장 안내](evaluation/EVALUATION_GUIDE.md) · [추적표](evaluation/traceability.md). 사전 설계 19/19, DRAFTED 19/19, 실제 VERIFIED/REPRODUCED/REHEARSED/READY 각 0/19. 문서 범위만 변경했다. 다음 작업은 장별 교안·실습에서 해당 평가 자료를 보완한다.

## 현행 제1장 작성 기록

- [교안](chapters/01-mission-and-operations.md) · [실습](labs/01-mission-and-operations.md): 문서 작성 완료.
- 관련 기초 평가 ID: B4-1-E01, B4-1-E02, B4-1-E03, B4-1-E04, B4-1-E05, B4-1-E06, B4-1-E07, B4-1-E08, B4-1-E13, B4-1-E14, B4-1-E15, B4-1-E16. 기존 추적표 및 공식 원문 유지.
- 실제 명령 실행·미션 구현·시험 증거·학습자 숙달: NOT_VERIFIED. 다음: 제2장. 격리 Ubuntu 실습 환경 구축.

## 현행 제2장 작성 기록

- [교안](chapters/02-isolated-ubuntu-environment.md) · [실습](labs/02-isolated-ubuntu-environment.md): 작성 완료.
- 관련 기초·준비 평가 ID: B4-1-E01, B4-1-E02, B4-1-E04, B4-1-E05, B4-1-E07, B4-1-E11, B4-1-E13, B4-1-E18. 기존 추적표 및 공식 원문 유지.
- 실제 환경 설정·앱 실행·증거·학습자 숙달: NOT_VERIFIED. 다음: 제3장. SSH 보안과 방화벽 구성.

## 현행 제3장 작성 기록

- [교안](chapters/03-ssh-and-firewall.md) · [실습](labs/03-ssh-and-firewall.md): 작성 완료.
- 관련 평가 ID: B4-1-E01, B4-1-E02, B4-1-E13, B4-1-E18. 원문 및 추적표 유지.
- 실제 설정·실행·검증 증거·학습자 숙달: NOT_VERIFIED. 다음: 제4장. 역할 기반 사용자·그룹 구성.

## 현행 제4장 작성 기록

- [교안](chapters/04-users-and-groups.md) · [실습](labs/04-users-and-groups.md): 작성 완료.
- 관련 평가 ID: B4-1-E03, B4-1-E11, B4-1-E14. 원문·추적표 보존.
- 실제 사용자 환경 및 평가 증거 NOT_VERIFIED. 다음: 제5장. 디렉터리와 접근 제어.

## 현행 제5장 작성 기록

- [교안](chapters/05-directory-and-access-control.md) · [실습](labs/05-directory-and-access-control.md): 작성 완료.
- 관련 평가 ID: B4-1-E03, B4-1-E11, B4-1-E14. 원문·추적표 보존.
- 실제 사용자 환경 및 평가 증거 NOT_VERIFIED. 다음: 제6장. 제공 앱 실행 및 부트 점검.

## 현행 제6장 작성 기록

- [교안](chapters/06-agent-boot-check.md) · [실습](labs/06-agent-boot-check.md): 작성 완료.
- 관련 평가 ID: B4-1-E04, B4-1-E18. 원문·추적표 유지.
- 사용자 VM 실행 및 실제 증거 NOT_VERIFIED. 다음: 제7장. Bash 관제 스크립트와 정상 동작 확인.

## 현행 제7장 작성 기록

- [교안](chapters/07-bash-health-check.md) · [실습](labs/07-bash-health-check.md): 작성 완료.
- 관련 평가 ID: B4-1-E05, B4-1-E09, B4-1-E11, B4-1-E15, B4-1-E17, B4-1-E18. 원문·추적표 유지.
- 격리 Bash 분기 시험 4/4 PASS. 사용자 VM 및 평가 근거 NOT_VERIFIED. 다음: 제8장. CPU·메모리·디스크 측정과 임계값.

## 현행 제8장 작성 기록

- [교안](chapters/08-resource-metrics-and-thresholds.md) · [실습](labs/08-resource-metrics-and-thresholds.md): 작성 완료.
- Bash 독립 시험 8/8 PASS. 평가 ID: B4-1-E06, B4-1-E10, B4-1-E15, B4-1-E17. 공식 추적표 유지.
- 실제 사용자 환경 및 평가 증거 NOT_VERIFIED. 다음: 제9장. 로그 누적 및 용량 관리.

## 현행 제9장 작성 기록

- [교안](chapters/09-log-append-and-rotation.md) · [실습](labs/09-log-append-and-rotation.md): 작성 완료.
- 독립 시험 8/8 PASS, 실제 VM/통합·사용자 숙달 NOT_VERIFIED.
- 평가 ID: B4-1-E06, B4-1-E08, B4-1-E10, B4-1-E12, B4-1-E16, B4-1-E17, B4-1-E19. 공식 원문·추적표 유지. 다음: 제10장. cron 자동 실행과 운영 검증.

## 현행 제10장 작성 기록

- [교안](chapters/10-cron-and-operational-verification.md) · [실습](labs/10-cron-and-operational-verification.md): 작성 완료.
- 통합 모의 분기 6/6 PASS, E05/E07/E11 연결. 실제 cron·권한·사용자 숙달 NOT_VERIFIED.
- 다음: 제11장. 선택 과제: 통계 및 시간 기반 로그 보존.

## 현행 제11장 작성 기록

- [교안](chapters/11-optional-statistics-and-retention.md) · [실습](labs/11-optional-statistics-and-retention.md): 작성 완료.
- 선택 시험 7/7 PASS. E19 보충 연결, 활성 로그 제외 설계 및 운영 적용 한계 기록. 사용자 환경 NOT_VERIFIED.
- 다음: 제12장. 통합 검증 및 제출 자료 정리.

## 현행 제12장 작성 기록

- [교안](chapters/12-integration-and-deliverables.md) · [실습](labs/12-integration-and-deliverables.md): 작성 완료. 전체 12/12장 완료.
- 기존 관제 통합 분기 재시험 6/6 PASS. 평가 연결 B4-1-E17, B4-1-E19. 실제 제출·사용자 숙달 NOT_VERIFIED.
- 다음: 실제 검증 및 근거 확보(07). 추가 장을 작성하지 않는다.

## MISSION-DEV-20261212-01 수행 내역

공식 12장과 평가 ID 19개를 유지했다. 로컬 `main`의 초기 커밋 `1919ae8`과 기존 미추적 `.venv/`를 보존하고, 원격 `main`의 `c05a4f6b794cd12dc0f690a8f9a232f2359ce1e3`에서 `codex/b4-1-mission-dev-20261212-01`을 만들었다. 시험 대상 구현 커밋은 [c1330f71](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/commit/c1330f71dcbbb17b2febe80af07b1da5b0fed383)이다. 기존 보관 스크립트를 [실행 코드](../bin/monitor.sh)로 옮겨 현행 실습 경로에 맞췄다. [cron 일정](../deploy/agent-admin.crontab)과 재현 시험을 추가했다.

### 시험 명령과 실제 결과

2026-12-12 13:21 KST, Ubuntu 24.04.5 LTS x86_64, Bash 5.2.21. 실제 앱 시험은 Bubblewrap으로 파일시스템·프로세스·네트워크를 분리했다. 격리된 사용자 `agent-admin`(UID 1001)과 임시 로그·cron 저장 경로를 사용했다. CPU·메모리는 그 환경의 `/proc`에서 읽은 값이고 디스크는 격리 환경의 루트 파일시스템이다. 아래 수치는 사용자 VM을 실측한 값으로 사용할 수 없다.

| 명령 | 기대와 실제 결과 | 상태 |
|---|---|---|
| `unzip -tq assets/agent-app.zip`, `git hash-object assets/agent-app.zip` | CRC 오류 없음. 기존 기록과 같은 Git blob `a5d6f5c…4f7c43d2e8e4` | PASS |
| 각 스크립트에 `bash -n`, `shellcheck -x bin/monitor.sh tests/monitor-test.sh tests/monitor-live.sh` | Bash 문법과 ShellCheck 통과 | PASS |
| `bash tests/monitor-test.sh` | 모의 입력 3건으로 리슨 PID·주소 일치, 20/10/80 경계 및 초과, UFW 상태 파싱 확인. 실제 임시 파일 5건으로 두 줄 누적, 정확한 10 MB 경계, 최대 10개, 동시 쓰기, 심볼릭 링크 거부 확인 | PASS 8/8 |
| `timeout 30s bash tests/monitor-live.sh` | 제공 x86 실행 파일 부트 5/5 [OK]·`Agent READY`·`0.0.0.0:15034` 리슨. 수동 실행 2회가 로그 2줄을 추가. UFW 조회 불가·메모리 초과 경고에도 기록. 앱이 없는 경우와 앱이 별도 네트워크에서 리슨하는 경우 모두 종료 코드 1, 추가 기록 없음 | PASS 4/4 |
| 위 실환경 시험 내부의 `crontab -n /agent-admin.crontab` | 격리된 cron 저장 경로에서 문법 통과. 일정 설치 없음 | PASS (문법만) |
| 공식 문서대로 `AGENT_KEY_PATH`에 `api_keys/t_secret.key`를 지정한 제공 x86 앱 부트 | 2단계 `Key Path Mismatch`. 디렉터리를 지정한 다음 시험에서도 `t_secret.key`만 있으면 3단계 `Missing File: secret.key` | FAIL (공식 표기대로 실행) |
| SSH·UFW 규칙·역할별 권한·cron 자동 누적·사용자 VM | 복구 콘솔과 관리자 권한이 확보된 전용 다중 계정 실습 VM 미확인. 이번 격리는 사용자 한 명만 매핑하며 SSH·UFW·ACL 도구가 없었다 | NOT_VERIFIED |

공급 바이너리를 고치지 않고, 격리 시험에서 `AGENT_KEY_PATH=/srv/agent-app/api_keys`와 디렉터리 안의 `secret.key`를 사용해 부트를 통과했다. `docs/mission.md` 및 교안의 `t_secret.key` 기재는 보존했다. 실제 사용자 VM 적용 전에 공급 파일과 공식 기재의 불일치를 확인해야 한다. ARM64는 ZIP 무결성만 확인했다.

### 평가 ID별 근거

PASS는 아래의 격리 실행 결과에 한정한다. 사용자 VM과 학습자의 설명·재현은 전 항목 NOT_VERIFIED다.

| 평가 ID | 근거 | 실행 검증 |
|---|---|---|
| E01 | SSH 20022와 Root 접속 차단은 전용 VM 필요 | NOT_VERIFIED |
| E02 | 실제 방화벽 활성·허용/차단 시험 미실행 | NOT_VERIFIED |
| E03 | 격리 단일 사용자 시험만 수행. 역할 계정 3개와 그룹 2개는 미검증 | NOT_VERIFIED |
| E04 | 제공 x86 앱 부트 5/5 [OK], READY, TCP 15034. 바이너리가 요구한 키 경로 사용 | PASS |
| E05 | 실제 앱 정상, 앱 없음과 리슨 없음 각각 종료 1, 두 실패에서 로그 줄 수 유지 | PASS |
| E06 | 격리 환경의 지정 절대 경로에 포맷과 PID가 일치하는 실제 2줄 | PASS |
| E07 | 일정 문법만 통과. 실제 매분 실행과 로그 증가는 미검증 | NOT_VERIFIED |
| E08 | 실제 임시 파일에서 10,000,000바이트 도달 및 초과 시점과 활성 포함 10개 보존 관측 | PASS |
| E09 | `ps`, `/proc/<pid>/exe`, `ss`의 동일 PID 대조 확인. 설명 실습 미실시 | NOT_VERIFIED |
| E10 | `/proc/stat`, `/proc/meminfo`, `df -P /` 값과 실제 로그 확보. 설명 실습 미실시 | NOT_VERIFIED |
| E11 | 설치 명령과 750 검증 방법 준비. 실제 agent-dev 소유 및 agent-admin 실행 조합 미검증 | NOT_VERIFIED |
| E12 | 실제 회전 결과와 `append_log` 구현 확보. 설명 실습 미실시 | NOT_VERIFIED |
| E13 | SSH 접속 허용·거부 시연 미실행 | NOT_VERIFIED |
| E14 | ACL 및 계정별 읽기·쓰기 결과 미확보 | NOT_VERIFIED |
| E15 | 실제 UFW 조회 불가·메모리 초과 경고 뒤 종료 0과 로그 확인. UFW 비활성 상태는 모의 입력. 설명 실습 미실시 | NOT_VERIFIED |
| E16 | `>>` 누적 및 실제 기록 2줄 확인. 설명 실습 미실시 | NOT_VERIFIED |
| E17 | 대상 실행 파일·포트·로그·임계값 코드 위치 연결. 대상 변경 설명 실습 미실시 | NOT_VERIFIED |
| E18 | 프로세스만 보이는 별도 네트워크에서 리슨 실패 재현. 진단 순서 설명 실습 미실시 | NOT_VERIFIED |
| E19 | 한도와 회전은 시험으로 확인. 실제 디스크 급증 대응 실습 미실시 | NOT_VERIFIED |

### 전용 실습 VM 실행 및 B4-2 인계

1. [격리 환경과 복구 절차](labs/02-isolated-ubuntu-environment.md)를 먼저 확인한다. SSH, 방화벽, 역할 계정과 ACL은 전용 VM의 콘솔과 복구 스냅샷 확보 후 [제3–5장 실습](labs/03-ssh-and-firewall.md) 기준으로 설정·검증한다. 기존 보안 설정과 일정은 백업한다.
2. 전용 VM 저장소에서 `bin/monitor.sh`를 `/srv/agent-app/bin/monitor.sh`에 배치한다. 이미 파일이 있으면 해시를 비교하고 백업한 뒤 반영한다. 디렉터리가 준비된 새 경로의 설치 명령은 `sudo -n install -o agent-dev -g agent-core -m 750 bin/monitor.sh /srv/agent-app/bin/monitor.sh`이다. 앱을 같은 `AGENT_HOME`의 최상위에 놓고 실제 앱 환경 변수와 키 파일 요구를 확인한다. 로그 디렉터리는 `agent-admin:agent-core`·`2770`이다. 관제는 UFW 상태 조회만 하며 권한 또는 도구가 없으면 경고를 출력한다.
3. `sudo -n -u agent-admin /srv/agent-app/bin/monitor.sh`가 성공한 뒤 `sudo -n -u agent-admin crontab -e`로 [등록용 일정](../deploy/agent-admin.crontab)의 작업 한 줄을 추가한다. 기존 일정의 다른 줄을 보존하고 같은 작업을 중복 등록하지 않는다. `crontab -l`과 1~2분 전후의 로그 타임스탬프·줄 수를 비교한다. 회전이 있으면 `.1`도 확인한다. 복구가 필요하면 추가한 한 줄만 제거하고 교체가 있었다면 승인된 백업본을 복원한다.
4. B4-2에는 실행 조건 `agent-admin`, TCP `15034`, 스크립트 설치 경로, 임계값 `20/10/80%`와 부트·PID·리슨 근거를 함께 인계한다. `/var/log/agent-app/monitor.log`와 존재하는 `.1`~`.9`를 오래된 순으로 보존하고 캡처 시각·시간대·커밋을 기록한다. 공유 환경 정보와 키는 인계 자료에서 제외한다. 종료 코드 `0`은 기록 완료, `1`은 프로세스·포트 상태 실패, `2`는 환경·측정·기록 오류다. 실패 시 정상 표본을 추가하지 않는다.

격리 시험의 실제 로그 일부(UTC, 임시 환경에서 직접 관측):

```text
[2026-12-12 04:21:35] PID:6 CPU:7.87% MEM:42.49% DISK_USED:0%
[2026-12-12 04:21:36] PID:6 CPU:7.49% MEM:42.67% DISK_USED:0%
```
