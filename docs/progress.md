# B4-1 진행 관리

- 기준: 2026-12-12 문서 표준화 V1.3.0. [미션](mission.md) · [평가 원문](evaluation/criteria.md) · [추적표](evaluation/traceability.md) · [README](../README.md).
- 현행 12장과 평가 문항 19개를 유지한다. 이전 단계별 검증 기록은 당시의 상태를 보존한다. 2026-12-17 독립 VM 통합 10/10과 [사용자 환경 직접 실습 결과](submission/final-report-user-environment-20261217.md)를 추가했다. 개인 설명·시연 및 공식 채점은 미확인이다.

| 단계 | 상태 | 근거 |
|---|---|---|
| 01 미션 원문 분석 | DONE | 제공 원문 확보 |
| 02 공식 평가 분석 | DONE | 19개 원문·ID 유지 |
| 03 평가 대응 사전 설계 | DONE | 19개 답변·근거·재현·심화 초안, 실제 시험 미실시 |
| 04 학습 목차 검토 및 연결 | DONE | 현행 12장 및 문항별 연결 |
| 05 장별 따라하기 교안 | COMPLETE | 현행 12장 중 제1~12장 작성 완료 (12/12); 기존 자료 유지 |
| 06 장별 실습 및 개발 | DONE | 교안 12/12 유지. 관제·cron·공식 키 파일 호환 실행과 전용 VM 적용 확인 |
| 07 실제 검증 및 근거 확보 | DONE | 격리 시험과 전용 Ubuntu VM에서 필수 요구사항 11/11 확인. 증거 8종과 재현 명령 기록 |
| 08 평가 대응 자료 최종 완성 | DONE | 19/19 답변·기술 설명·코드·실제 근거·재현 명령 연결. 기능형 시험 8/19 PASS, 설명·시연 11/19 NOT_VERIFIED 유지 |
| 09 발표 및 포트폴리오 제작 | DONE | 발표 슬라이드 10개, 8분 대본, 시연과 대체 경로, 포트폴리오 요약 작성 완료 |
| 10 독립 모의 평가 및 최종 인수 | IN_PROGRESS | 사용자 환경 필수 증거 8종 정리, 독립 통합 10/10, 문항별 답변 19개 확보. 일부 직접 장애 시험 및 설명·시연·공식 평가 NOT_VERIFIED |

## 문서 표준화
초기 표준화 6종 반영 후 사용자 요청에 따라 AGENTS/README_TEMPLATE/README/mission-profile/progress 5종 갱신. 추적표·공식 원문·백업 유지. 구현·배포·실습은 이번 범위 아님. 다음 작업은 승인된 장별 교안 또는 요청 범위만 수행한다.

## 이전 이력
[표준화 전 진행 기록](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/blob/654b8d08c96e9ced1a44a528450f2635836d1b8a/docs/progress.md). [기존 자료](../backup/).

## 평가 우선 적용
[평가 현장 안내](evaluation/EVALUATION_GUIDE.md) · [추적표](evaluation/traceability.md). 문서 표준화 당시 19개 사전 설계를 시작했다. 현재 문항별 기술 자료와 직접 수행 상태는 후속 기록에 있다.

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

## MISSION-NEXT-20261212-02 후속 수행 내역

시작 기준은 직전 반영 커밋 `1c081fcd9e218fbb426ce401055517f1f04d9583`이다. 기존 관제와 회전 구현을 재개발하지 않았다. 공식 키 파일을 보존하면서 제공 앱에 맞는 환경 변수를 전달하는 [실행 스크립트](../bin/start-agent.sh)와 [전용 VM 검증 절차](../tests/monitor-vm.sh)를 추가했다. 사용자 작업용 `.venv/`, 공식 미션·평가 원문, 교안 12장과 백업을 보존했다.

[요구사항 수행 내역 및 시험 근거](evidence/verification.md)에 실제 시험 명령, 원본 이미지와 복구 조건, 첫 VM의 SSH 준비 오류, 공식 키 파일을 사용하는 실행 조건을 기록했다.

### 실제 시험 결과와 평가 ID

후속 코드 커밋은 [1a40d2c6](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/commit/1a40d2c69cd187250b7e406920152463ae8ddf8d)이다. 2026-12-12 14:04 KST에 시작한 재검증은 전용 Ubuntu 24.04.5 LTS x86_64 VM에서 `bash /mnt/b41/tests/monitor-vm.sh /mnt/b41`로 수행했다. **최종 11 PASS, 0 FAIL**, 검증 종료 코드 0 및 VM 정상 종료를 확인했다. 첫 VM은 `sshd -t`에 필요한 `/run/sshd` 준비가 빠져 1건 실패했다. 환경 준비를 보완하고 새 쓰기 분리 디스크에서 통과했다. 별도 사용자 네임스페이스의 루트 거부 1건, `bash -n`, ShellCheck도 통과했다. 이전 관제 실패 분기와 10 MB·10개 회전 결과는 코드가 동일해 기존 근거를 유지했다.

| 평가 ID | 이번까지 확보한 근거 | 상태 |
|---|---|---|
| E01 | SSH TCP 20022만 리슨. 별도 클라이언트 일반 사용자 성공, Root 거부 | PASS |
| E02 | UFW 기본 인바운드 거부. TCP 20022·15034 접속 성공 및 실제 리슨 중인 TCP 15035 차단 | PASS |
| E03 | 3개 계정과 2개 그룹의 실제 구성원 확인 | PASS |
| E04 | 공식 키 파일을 사용해 부트 5단계 및 `Agent READY`, 포트 15034 | PASS |
| E05 | 기존 실제 정상·프로세스 없음·포트 없음 시험과 이번 VM의 정상 관제 | PASS |
| E06 | 이번 VM의 지정 경로에 수동 2줄과 자동 1줄 누적 | PASS |
| E07 | 실제 `agent-admin` cron 실행 및 17초 뒤 로그 2→3줄 | PASS |
| E08 | 기존 실제 임시 파일에서 10,000,000바이트·10개 회전 | PASS |
| E09·E10 | 실제 PID·포트 대조와 CPU·메모리·디스크 수집. 사용자 설명 미확인 | NOT_VERIFIED |
| E11·E14 | 실제 소유자·750·계정별 실행 및 ACL 허용·거부. 사용자 설명 미확인 | NOT_VERIFIED |
| E12·E16 | 회전·누적 구현과 실측 로그. 사용자 설명 미확인 | NOT_VERIFIED |
| E13 | 실제 SSH 접속 허용·거부. 위협 모델 설명 미확인 | NOT_VERIFIED |
| E15 | 실제 UFW 비활성 및 CPU·메모리·디스크 초과에도 기록 성공. 사용자 설명 미확인 | NOT_VERIFIED |
| E17·E18·E19 | 현행 코드, 포트 부재와 회전 시험 근거. 대상 변경·장애 대응 설명 미확인 | NOT_VERIFIED |

### B4-2 인계 및 남은 확인

- 실행일과 시간대, 실제 부트·리슨·경고·자동 로그 세 줄은 [검증 근거](evidence/verification.md#전용-vm-시험-결과)에 있다. cron은 05:05:50 UTC 등록, 05:06:01 실행, 05:06:06 기록을 남겼다.
- B4-2에서 사용할 조건은 `agent-admin` 실행, `AGENT_HOME=/srv/agent-app`, TCP 15034, `t_secret.key`와 같은 디렉터리의 `secret.key` 상대 링크, `bin/start-agent.sh`, `agent-dev:agent-core`·750인 `bin/monitor.sh`, `agent-admin` 매분 일정이다. 로그 원본은 `/var/log/agent-app/monitor.log`와 회전분 `.1`~`.9`다.
- 전용 VM 기준 필수 기술 검증을 완료했다. 사용자 소유 VM의 설치와 직접 재현, 평가 설명·시연은 미확인이다. 제공 프로그램을 직접 시작하면 공식 키 파일명과 환경 변수 기재의 차이가 있으므로 기록한 호환 스크립트로 실행한다.

## MISSION-FINAL-PREP-20261212-03 수행 내역

직전 반영 커밋 `a30888714713e7dbce29da3df3f3cbaeea078ada`에서 기존 작업 브랜치 `codex/b4-1-mission-dev-20261212-01`를 이어 썼다. 기존 관제·cron·앱 실행 코드, 12장과 19개 질문·식별자, B4-2 인계 기록을 보존했다.

| 단계 | 산출물 및 확인 상태 |
|---|---|
| 08 기술 자료 | [평가 안내](evaluation/EVALUATION_GUIDE.md), [답변](evaluation/answers.md), [기술 설명](evaluation/explanations.md), [재현 명령](evaluation/reproduction.md), [추가 질문](evaluation/expert-qa.md), [추적표](evaluation/traceability.md)를 연결했다. E01–E08은 기존 기능형 PASS다. E09–E19는 포트·소유권·ACL·cron·자원 수집·누적·회전 근거를 연결했고 학습자의 설명·시연은 NOT_VERIFIED다. |
| 09 발표 자료 | [슬라이드 10개](presentation/slides.md), [8분 대본](presentation/script.md), [핵심 시연과 저장 기록 대체 경로](presentation/demo.md), [포트폴리오 요약](presentation/portfolio.md)을 작성했다. 실측과 확장 제안의 범위를 표시했다. |
| 10 학습자 재현 준비 | [기존 문항 19개 모의 평가](evaluation/rehearsal.md)와 [직접 재현 체크리스트](evaluation/checklist.md)를 준비했다. 사용자 수행·독립 최종 인수는 미실시다. |

변경 파일은 `README.md`, `docs/progress.md`, `docs/evaluation/`의 안내·답변·체크리스트·설명·추가 질문·모의 평가·재현 절차·추적표, `docs/evidence/verification.md`, `docs/presentation/`의 슬라이드·대본·시연·포트폴리오 4개다. [전용 VM과 회전·포트 실패 근거](evidence/verification.md)가 발표 및 평가 자료의 증거 원본이다.

### 최종 자료 검사

이번에는 저장된 실행 결과를 인용하고 기능·VM 시험을 반복하지 않았다. 아래 4개는 최종 자료 검사 결과다.

| 검사 명령 또는 방법 | 실제 결과 | 상태 |
|---|---|---|
| `git diff --exit-code a3088871 -- AGENTS.md bin deploy tests assets backup docs/mission.md docs/evaluation/criteria.md docs/chapters docs/labs` 및 Python 비교 | 공식 질문·ID 19개, 교안 12장, 11/11·8/19 시험 상태, 기존 B4-2 기록과 코드 유지 | PASS |
| 변경 Markdown마다 `pandoc -f gfm -t html5` 및 내부 링크 검사 | Markdown 15개 렌더링, 내부 링크와 앵커 766개 확인 | PASS |
| Bash 코드 블록마다 `bash -n` | 예시 24개 문법 확인 | PASS |
| Python으로 슬라이드·대본 제목과 시각·실측 로그 대조 | 지정 순서 10개, 대본 8분, 슬라이드에 인용한 두 로그 줄이 기존 VM 기록과 일치 | PASS |

최종 자료 검사 4 PASS, 0 FAIL이다. 사용자 직접 재현과 공식 평가는 NOT_VERIFIED다.

사용자 소유 VM에서의 직접 재현과 설명, 공식 평가가 남아 있다. 학습자는 승인된 격리 VM에서 [재현 체크리스트](evaluation/checklist.md)를 한 차례 직접 수행하고 기록란에 관측 결과를 남긴다.

## 2026-12-16 B4-1 통합 개선

기준 개발 커밋 543b5d87959b5e8393d955706219f5fa8ca74c2d. 사용자 요청으로 [KP01~KP10 로드맵](../ROADMAP.md)을 수립하고 승인된 보완 범위를 반영했다. 기존 12장·19문항·공식 원문·배포 경로·backup·제공 ZIP과 검증 원본을 보존한다. 관제·앱 실행은 한글 주석만 수정했으며 기본 cron은 바꾸지 않았다.

- [통합 설계·함수 지도](architecture/design.md), [운영·장애 대응 안내](operations.md), [평가·코드·발표 연결](evaluation/code-map.md).
- 환경 변수 계약 점검과 선택 진단 전달을 별도 실행 도구로 추가. 공식 설정값과 로그 형식, 0/1/2 상태를 유지한다.
- 기존 시험 8/8, 신규 격리 시험 6/6, Bash 문법 확인. [실제 시험 기록](evidence/improvement-verification.md). [GitHub Actions #1](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/actions/runs/49580758108)도 성공했다. 실제 사용자 Ubuntu VM 운영 적용은 별도로 확인한다.
- KP10의 사용자 VM 직접 재현, 실제 시스템 로그 전달 및 E09~E19 설명·시연, 독립 최종 인수·공식 평가 NOT_VERIFIED. 기존 VM 검증은 과거 기록이며 새 VM 검증으로 보고하지 않는다.
- 별도 실제 개발 실행기 또는 독립 평가팀은 사용하지 않았다. ChatGPT가 요청 분석·구현·격리 시험·자료 검토를 순차 수행했다.

### KP10 기술 검증 및 인수 준비

- GitHub 호스팅 Ubuntu 24.04의 실제 logger/journal 전달 확인을 CI에 추가했다. [GitHub Actions #2](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/actions/runs/49628682047)에서 기존 8건·신규 6건·실제 journal 2건(합계 16 PASS)을 작업 로그에서 확인했다.
- [실제 로그 전달 근거](evidence/improvement-verification.md#kp10-후속-실제-시스템-로그-검증) 및 [최종 인수 점검](evaluation/final-handoff.md) 추가. 시험 출력은 가상의 관제 메시지이며 시스템 로그 API의 실제 동작을 시험한 것이다.
- 개발 브랜치의 기술 개선·CI 검증 범위는 완료한다. 사용자 소유 VM 실행과 관찰 기록, E09~E19 설명·시연, 공식 평가는 NOT_VERIFIED다.
- 제공 애플리케이션, 기존 관제 로직, 운영 환경, 데이터 및 기본 브랜치는 변경하지 않는다.

## 2026-12-16 최종 병합 및 제출 준비

- 사용자 승인에 따라 [PR #2](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/pull/2)를 main에 병합했다. 병합 커밋 [5982fab](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/commit/5982fab724bd5efa9c358655f85e775d3810d7fe), 개발 브랜치와 병합 트리 일치, 삭제 파일 0개. [main CI #4](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/actions/runs/49631987702) 실제 로그 16 PASS.
- [제출용 요구사항 수행 내역서](submission/final-report.md)에 공식 증거 8종과 당시 설정·확인 명령, 고정 버전의 관제 소스 링크, 이전 VM 및 main 자동 시험을 구분해 연결했다.
- [발표·평가 최종 점검](submission/presentation-review.md): 평가 자료 10종에서 각 E01~E19를 확인했고 발표 10장과 대본 제목·순서 일치, 00:00~08:00 연속 시간 배분 확인. 사용자 실제 답변/발표는 미검증이다.
- 기술 자료와 문서 준비는 완료한다. 사용자가 직접 수행한 환경·증거·기여·공식 평가 및 제출 결과는 미확인으로 유지한다. 기존 소스·공식 미션/평가 원문·12장 교안·12장 실습 및 발표 원고와 대본은 변경하지 않는다.

## 2026-12-17 초기 패키지 준비 스크립트 추가

- 사용자 요청에 따라 [초기 패키지 스크립트](../bin/mission-4-1-install-packages.sh)를 추가하고 README 빠른 시작과 [제2장 실습](labs/02-isolated-ubuntu-environment.md)에 연결했다. GitHub 명령줄 도구(gh)와 텍스트 편집기(nano)를 기본 설치 목록에 포함한다.
- 기본 도구 설치와 서비스 패키지 설치를 분리했다. `--check`는 읽기 전용이고 `--services`는 전용 VM 콘솔·복구 조건을 확인한 경우에만 사용한다. 운영 설정, 제공 앱, 관제 스크립트, 기존 cron 일정, 공식 원문·평가 문항·목차는 변경하지 않는다.
- 2026-12-17 KST, ChatGPT의 Debian 13 격리 작업 환경에서 `bash -n` 문법 검사, 도움말, 잘못된 옵션 및 Ubuntu 이외 OS 차단(종료 코드 2)을 확인했다. 실제 Ubuntu 패키지 설치 및 사용자 서비스 동작은 NOT_VERIFIED. 독립 개발·검증팀은 사용하지 않았다.

## 2026-12-17 SSH·UFW·사용자/그룹 초기 설정 자동화

- 사용자 요청에 따라 [단계별 설정 스크립트](../bin/mission-4-1-setup-system.sh)와 [안전 모의 시험](../tests/system-setup-test.sh)을 추가했다. SSH 20022/Root 차단, UFW TCP 20022·15034 수신 허용 및 기본 차단, 세 사용자 및 두 역할 그룹에 한정한다.
- 기본 `--check` 읽기 전용, `--apply`는 가상 머신 문자 콘솔·스냅샷 및 확인 문구를 요구한다. 충돌은 중단, SSH와 방화벽 실패 시 백업 기반 복구를 시도한다. 계정 부분 실패는 자동 삭제하지 않고 스냅샷 복구를 안내한다. 기존 관제, 앱, cron, 공식 요구사항·평가 19문항·목차 12장은 변경하지 않는다. ACL, 인증 수단, 실제 서비스 운영은 이 작업의 범위가 아니다.
- 2026-12-17 KST, ChatGPT Debian 13 격리 작업 환경에서 `bash -n` 2개 및 `bash tests/system-setup-test.sh` 모의/읽기 전용 검사 32/32 PASS. 검사 범위: OS·콘솔·SSH 유효값·충돌 설정·UFW 규칙/IP 버전·재시작 순서·복구 명령·사용자/그룹 구성·일괄 적용 차단. 실제 systemctl/ufw/계정 변경은 실행하지 않았다. 기존 GitHub 자동화 시험에 신규 모의 시험을 연결했다.
- 실제 Ubuntu VM 적용, 복구 동작, SSH 로그인/외부 포트 차단, 사용자 실습 및 공식 평가는 NOT_VERIFIED. 독립 개발 실행기 없이 ChatGPT가 순차 수행했다.

## 2026-12-17 초기 시스템 설정 실행 점검

- `main`은 GitHub와 동일한 `c295dbe`였다. Ubuntu 24.04.5 컨테이너에서 패키지 조회 18개를 확인했고, 설정 모의 시험 32건과 관제·진단 시험 14건이 통과했다.
- 전용 VM 콘솔과 관리자 권한이 필요한 패키지 설치, SSH·UFW·계정 적용과 통합 검증은 BLOCKED다. VM에서의 검증 순서, 사용자 직접 확인 항목, 후속 자동화 계획을 기록했다. [초기 시스템 설정 작업 보고서](evidence/initial-system-setup-report.md)

## 2026-12-17 독립 검증과 사용자 환경 최종 실습 기록

- 기준 커밋 `4fd83c3`(PR #7). [독립 Ubuntu VM 증거](evidence/2026-12-17-independent-vm.md): 10/10 PASS, 종료 0. [병합 후 Bash 품질 검사](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/actions/runs/49940402308) 성공(50/50).
- 사용자 제공 터미널 기록: OrbStack Ubuntu 24.04.5 LTS x86_64/LXC, 패키지 19/19, 관제·개선·시스템 설정 시험 48/48(모의 및 실제 임시 파일 혼합). SSH 20022 및 Root 차단 설정, UFW 활성과 두 허용 TCP 포트, 역할 3계정·2그룹, 실제 ACL 파일 접근 9/9, 앱 Boot 5/5 및 iMac→15034 접속, 관제 종료 0·MEM 경고 후 기록, cron 65초 대기 후 로그 1→2줄을 확인했다.
- [최신 요구사항 수행 내역서 및 공식 평가 19문항](submission/final-report-user-environment-20261217.md): 필수 증거 8종을 정리했다. 사용자 직접 Root 거부·제3포트 차등 차단·앱 중단 후 관제 exit 1·운영 로그 강제 회전 등 미실행 항목은 독립 시험 및 사용자 실측과 분리했다. 원본 증거는 사용자가 제공한 대화상 출력이며 공식 평가나 사용자 숙달은 NOT_VERIFIED로 유지한다.
- 이번 변경은 보고서와 연결 문서만 반영한다. 공식 원문, 평가 19문항, 승인 목차, 구현 코드, 운영 설정 및 이전 증거는 유지한다. 사용자 기기에서 추가 재실행·설정 변경하지 않는다.

## 2026-12-17 최종 로컬 백업 및 B4-2 인수

- **DONE** 문서와 백업. `main` 기준 `0573b1f`에서 11:37:36~11:38:41 KST에 수집했다. 관제 로그 전체 30줄, 앱 로그 1,248줄, 미션 관련 저널, 기존 시험 자료 및 보호 백업 존재 목록을 보존했다. 비공개 수집 파일 63개와 수집 목록의 SHA-256을 확인했다. [수집 범위·증거 8종·평가 19문항](evidence/2026-12-17-local/README.md)
- **실제 운영 관측** SSH와 UFW는 활성 상태였다. 두 시점 모두 Agent App 프로세스와 TCP 15034 리스너가 없었다. cron 실행 명령은 31→32건으로 늘었고 관제 표본은 30줄로 유지됐다. 프로세스나 서비스를 재시작하지 않았다. [시점별 관측](evidence/2026-12-17-local/observations.md)
- **NOT_VERIFIED** 별도 원본 캡처, 이번 cron 실행의 종료 코드, 백업 복원, 학습자 시연 및 공식 채점. B4-2에는 보존한 표본을 인계할 수 있다. 신규 표본이 필요한 절차에는 앱 가동과 자동 기록 확인이 필요하다.
