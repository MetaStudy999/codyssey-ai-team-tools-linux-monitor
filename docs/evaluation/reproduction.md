# B4-1 문항별 재현 절차

아래 명령은 학습자 재현용이다. 각 문항의 근거 링크는 이전에 저장된 실제 시험을 가리킨다. 명령은 지정된 승인 전용 VM 또는 저장소에서 실행한다. SSH·방화벽·계정·서비스를 바꾸는 기존 시험은 복구 콘솔과 스냅샷이 있는 폐기 가능한 VM에서만 실행한다. 제시한 수치와 PID는 당시 실측이며 새 실행에서 달라질 수 있다.

[공식 평가 원문](criteria.md) · [평가 추적표](traceability.md) · [전용 VM 근거](../evidence/verification.md) · [VM 준비 및 복구](../labs/02-isolated-ubuntu-environment.md) · [핵심 시연](../presentation/demo.md)

## B4-1-E01

**공식 질의:** SSH 포트가 20022로 변경되었고, Root 원격 접속이 차단되었는가?

전용 VM 콘솔에서 유효 설정과 리슨을 확인한다. 키를 사전에 등록한 별도 실습 클라이언트의 접속 절차는 제3장 실습과 증거 기록을 따른다.

```bash
sudo -n sshd -T | grep -E '^(port|permitrootlogin) '
sudo -n ss -ltnp 'sport = :20022 or sport = :22'
```

**확인할 결과**　20022 리슨과 22 미리슨, `agent-admin` 접속 성공, Root 거부를 확인한다.

[저장된 실제 근거](../evidence/verification.md#ssh-20022-및-root-접속-차단) · [답변](answers.md#b4-1-e01) · [기술 설명](explanations.md#b4-1-e01)

## B4-1-E02

**공식 질의:** 방화벽이 활성화되어 있고(택1: UFW 또는 firewalld), 20022/tcp와 15034/tcp만 허용되는가?

전용 VM 콘솔에서 정책을 조회한다. 별도 클라이언트로 허용 포트와 제3포트를 비교할 때는 검증 스크립트의 격리 절차를 사용한다.

```bash
sudo -n ufw status verbose
sudo -n ss -ltnp 'sport = :20022 or sport = :15034 or sport = :15035'
```

**확인할 결과**　기본 인바운드 거부, 20022·15034 허용 규칙과 별도 클라이언트의 허용·거부 증거를 대조한다.

[저장된 실제 근거](../evidence/verification.md#ufw-허용차단) · [답변](answers.md#b4-1-e02) · [기술 설명](explanations.md#b4-1-e02)

## B4-1-E03

**공식 질의:** agent-admin/dev/test 계정과 agent-common/core 그룹이 요구사항대로 구성되어 있는가?

전용 VM에서 역할별 그룹 명부를 조회한다.

```bash
id agent-admin
id agent-dev
id agent-test
getent group agent-common agent-core
```

**확인할 결과**　공통 그룹 3명, 운영 그룹 2명을 대조한다.

[저장된 실제 근거](../evidence/verification.md#계정권한-및-앱-부트) · [답변](answers.md#b4-1-e03) · [기술 설명](explanations.md#b4-1-e03)

## B4-1-E04

**공식 질의:** 앱이 Boot Sequence 5단계 [OK]를 통과하고 “Agent READY”가 출력되는가?

승인된 전용 VM에서 실행 자료의 키·권한 준비를 마친 뒤 아래 명령으로 실행한다. 포트 확인은 두 번째 콘솔에서 하고, 수동 실행은 첫 콘솔의 Ctrl+C로 끝낸다.

```bash
sudo -n -u agent-admin env AGENT_HOME=/srv/agent-app AGENT_KEY_PATH=/srv/agent-app/api_keys/t_secret.key /srv/agent-app/bin/start-agent.sh
# 별도 VM 콘솔에서 확인
sudo -n ss -4 -ltnp 'sport = :15034'
```

**확인할 결과**　부트 5단계 `[OK]`, `Agent READY`, `0.0.0.0:15034` 및 비루트 실행을 확인한다.

[저장된 실제 근거](../evidence/verification.md#계정권한-및-앱-부트) · [답변](answers.md#b4-1-e04) · [기술 설명](explanations.md#b4-1-e04)

## B4-1-E05

**공식 질의:** monitor.sh가 프로세스/포트 상태를 점검하고, 비정상 상태에서 exit 1로 종료되는가?

정상 경로는 전용 VM에서 관제 한 건을 실행한다. 실패 경로는 격리 실습용으로 준비된 저장소에서 기존 Bubblewrap 시험만 사용한다.

```bash
# 전용 VM의 정상 경로
sudo -n -u agent-admin /srv/agent-app/bin/monitor.sh
printf 'exit=%s\n' "$?"
# 실패 분기 재현이 필요한 경우 저장소 루트에서
timeout 30s bash tests/monitor-live.sh
```

**확인할 결과**　정상 0, 격리 실패 각각 1과 추가 로그 없음의 차이를 확인한다.

[저장된 실제 근거](../evidence/verification.md#관제의-정상실패-분기) · [답변](answers.md#b4-1-e05) · [기술 설명](explanations.md#b4-1-e05)

## B4-1-E06

**공식 질의:** /var/log/agent-app/monitor.log가 지정 포맷으로 누적 기록되는가?

전용 VM 콘솔에서 기존 로그의 최근 표본을 읽는다. 줄 증가 확인이 필요하면 E07과 함께 진행한다.

```bash
sudo -n -u agent-admin tail -n 3 /var/log/agent-app/monitor.log
sudo -n -u agent-admin wc -l /var/log/agent-app/monitor.log
```

**확인할 결과**　세 표본에 지정 필드가 있는지와 자동 표본의 시각을 확인한다.

[저장된 실제 근거](../evidence/verification.md#매분-cron과-관제-로그) · [답변](answers.md#b4-1-e06) · [기술 설명](explanations.md#b4-1-e06)

## B4-1-E07

**공식 질의:** cron 매분 실행으로 monitor.log가 자동 증가하는가?

일정이 설치된 전용 VM에서 줄 수와 최근 로그를 조회한다. 수동 실행 없이 1~2분 후 줄 수·최근 로그·cron 저널을 다시 대조한다.

```bash
sudo -n crontab -u agent-admin -l
sudo -n -u agent-admin wc -l /var/log/agent-app/monitor.log
sudo -n -u agent-admin tail -n 2 /var/log/agent-app/monitor.log
sudo -n journalctl -u cron --since '2 minutes ago' --no-pager
```

**확인할 결과**　저널의 `agent-admin` 실행과 새 표본을 연결한다. 분 경계를 넘어 회전한 경우 최신 시각으로 비교한다.

[저장된 실제 근거](../evidence/verification.md#매분-cron과-관제-로그) · [답변](answers.md#b4-1-e07) · [기술 설명](explanations.md#b4-1-e07)

## B4-1-E08

**공식 질의:** monitor.log 용량 관리(10MB/10개)가 설정되어 있고 동작을 설명할 수 있는가?

용량 시험 재현이 필요한 학습자가 저장소 루트에서 임시 파일 회전 시험을 한 번 실행한다.

```bash
bash tests/monitor-test.sh
```

**확인할 결과**　10 MB 경계, 다음 추가 회전, 10개 유지 결과를 찾는다. 파서 모의 시험과 실제 파일 시험의 결과를 구분한다.

[저장된 실제 근거](../evidence/verification.md#회전-경계와-동시-기록) · [답변](answers.md#b4-1-e08) · [기술 설명](explanations.md#b4-1-e08)

## B4-1-E09

**공식 질의:** monitor.sh에서 프로세스 식별(pgrep/ps 등)과 포트 확인(ss/netstat 등)에 사용한 명령과 선택 이유를 설명할 수 있는가?

앱이 실행 중인 전용 VM에서 포트 조회의 PID를 확인한 뒤 아래 마지막 셸 입력으로 해당 PID만 대조한다.

```bash
sudo -n -u agent-admin ps -u agent-admin -o pid=,comm=
sudo -n -u agent-admin ss -4 -H -ltnp 'sport = :15034'
read -r -p 'ss에서 확인한 PID: ' pid
sudo -n -u agent-admin readlink "/proc/$pid/exe"
```

**확인할 결과**　실행 파일 경로, 동일 PID, IPv4 와일드카드 리슨 주소를 대조한다.

[저장된 실제 근거](../evidence/verification.md#관제-출력과-자원-경고) · [답변](answers.md#b4-1-e09) · [기술 설명](explanations.md#b4-1-e09)

## B4-1-E10

**공식 질의:** CPU/MEM/DISK 값을 어떤 방식으로 추출/파싱했고, 로그 포맷을 왜 그 형태로 고정했는지 설명할 수 있는가?

전용 VM에서 계산 입력과 실제 로그를 읽는다. 현재 값과 저장된 실측 시각의 값은 별도로 기록한다.

```bash
grep -m1 '^cpu ' /proc/stat
sleep 1
grep -m1 '^cpu ' /proc/stat
grep -E '^Mem(Total|Available):' /proc/meminfo
df -P /
sudo -n -u agent-admin tail -n 1 /var/log/agent-app/monitor.log
```

**확인할 결과**　세 지표가 어디에서 왔는지와 로그의 표시 정밀도를 설명한다.

[저장된 실제 근거](../evidence/verification.md#관제-출력과-자원-경고) · [답변](answers.md#b4-1-e10) · [기술 설명](explanations.md#b4-1-e10)

## B4-1-E11

**공식 질의:** 소유자(agent-dev)와 실행자(agent-admin, cron) 권한 정책을 어떻게 만족시켰는지(소유/그룹/권한) 설명할 수 있는가?

전용 VM에서 파일의 소유권, 실제 계정별 실행 비트와 등록된 cron을 확인한다.

```bash
stat -c '%U:%G:%a %n' /srv/agent-app/bin/monitor.sh
id agent-admin
sudo -n -u agent-admin test -x /srv/agent-app/bin/monitor.sh
printf 'admin check=%s\n' "$?"
sudo -n -u agent-test test -x /srv/agent-app/bin/monitor.sh
printf 'test check=%s\n' "$?"
sudo -n crontab -u agent-admin -l
```

**확인할 결과**　admin 실행 권한 확인은 0, test 확인은 1이다. `stat`·cron 저널도 함께 확인한다.

[저장된 실제 근거](../evidence/verification.md#계정권한-및-앱-부트) · [답변](answers.md#b4-1-e11) · [기술 설명](explanations.md#b4-1-e11)

## B4-1-E12

**공식 질의:** 용량 기반 로그 관리(10MB/10개)를 어떤 방식(logrotate/스크립트)으로 구현했는지 설명할 수 있는가?

저장소 루트에서 코드 위치를 확인하고, 직접 재현할 경우 E08의 임시 파일 시험을 공유한다.

```bash
rg -n '^append_log|flock|size \+ bytes|>> "\$log"' bin/monitor.sh
```

**확인할 결과**　잠금, 크기 비교, 회전, 추가 순서를 설명하고 기존 시험의 동시 기록 결과를 확인한다.

[저장된 실제 근거](../evidence/verification.md#회전-경계와-동시-기록) · [답변](answers.md#b4-1-e12) · [기술 설명](explanations.md#b4-1-e12)

## B4-1-E13

**공식 질의:** SSH 포트 변경과 Root 접속 차단이 왜 보안에 효과적인지 위협 모델 관점에서 설명할 수 있는가?

전용 VM에서 Root에 적용되는 유효 설정을 읽는다. SSH 접속의 비교는 E01의 기록과 재현 절차를 공유한다.

```bash
sudo -n sshd -T | grep -E '^(port|permitrootlogin|pubkeyauthentication) '
```

**확인할 결과**　포트 변경 효과의 한계와 Root 거부 정책을 실제 접속 결과로 설명한다.

[저장된 실제 근거](../evidence/verification.md#ssh-20022-및-root-접속-차단) · [답변](answers.md#b4-1-e13) · [기술 설명](explanations.md#b4-1-e13)

## B4-1-E14

**공식 질의:** api_keys와 로그 디렉토리를 agent-core로 제한한 이유를 “최소 권한 원칙”으로 설명할 수 있는가?

전용 VM에서 디렉터리 권한을 읽고, 기존 VM 시험의 임시 `access-check` 자료로 허용·거부를 대조한다. 실제 키나 로그에 쓰지 않는다.

```bash
sudo -n getfacl -cp /srv/agent-app/upload_files /srv/agent-app/api_keys /var/log/agent-app
id agent-test
```

**확인할 결과**　공유 읽기·쓰기 허용 및 두 비공개 경로의 읽기·쓰기 거부를 구분한다.

[저장된 실제 근거](../evidence/verification.md#계정권한-및-앱-부트) · [답변](answers.md#b4-1-e14) · [기술 설명](explanations.md#b4-1-e14)

## B4-1-E15

**공식 질의:** “경고는 출력하되 종료하지 않는 항목”(방화벽 비활성/임계치 초과)을 분리한 운영상의 이유를 설명할 수 있는가?

저장소에서 분기와 임계값을 살펴본다. 발표에서는 실측 경고와 경계 시험의 출처를 구분하고 방화벽을 비활성화하거나 부하를 재발생시키지 않는다.

```bash
rg -n '(_LIMIT=|warn_if_over|UFW inactive|fail_health)' bin/monitor.sh
```

**확인할 결과**　경고가 있어도 기록된 실제 두 줄과 상태 검사 실패 시 기록하지 않은 시험을 대조한다.

[저장된 실제 근거](../evidence/verification.md#관제-출력과-자원-경고) · [답변](answers.md#b4-1-e15) · [기술 설명](explanations.md#b4-1-e15)

## B4-1-E16

**공식 질의:** 리다이렉션 기호 `>` 와 `>>` 차이를 설명하고, 로그 누적에 `>>`가 필요한 이유를 설명할 수 있는가?

코드와 실측 로그를 읽어 비교한다. 사용자 로그를 `>`로 열어 실험할 필요는 없다.

```bash
rg -n 'noclobber|>> "\$log"' bin/monitor.sh
sudo -n -u agent-admin tail -n 3 /var/log/agent-app/monitor.log
```

**확인할 결과**　어떤 줄에서 파일을 만들고 어떤 줄에서 기존 파일에 기록하는지 설명한다.

[저장된 실제 근거](../evidence/verification.md#매분-cron과-관제-로그) · [답변](answers.md#b4-1-e16) · [기술 설명](explanations.md#b4-1-e16)

## B4-1-E17

**공식 질의:** 모니터링 대상이 웹 서버(Nginx 등)로 바뀐다면, monitor.sh에서 바꿔야 할 핵심 포인트(프로세스/포트/로그/임계값)를 설명할 수 있는가?

저장소에서 현재 구현의 변경 지점을 찾는다. 서비스 교체나 포트 변경 없이 설명한다.

```bash
rg -n '(^AGENT_PORT|_LIMIT=|^LOG_DIR|^app_path|^find_app_pids|^find_listener_pid|ps -u)' bin/monitor.sh
```

**확인할 결과**　프로세스·소켓·로그·임계값을 각각 지목하고 Nginx 실제 실행 결과는 미확인으로 남긴다.

[저장된 실제 근거](../evidence/verification.md#관제-출력과-자원-경고) · [답변](answers.md#b4-1-e17) · [기술 설명](explanations.md#b4-1-e17)

## B4-1-E18

**공식 질의:** “프로세스는 살아있는데 포트가 안 열리는 상황”을 발견했다면, 원인 후보와 확인 순서를 설명할 수 있는가?

전용 VM에서 로컬 프로세스·리스너부터 확인한다. 장애를 직접 재현할 경우 E05의 기존 분리 시험을 공유한다.

```bash
sudo -n -u agent-admin ps -u agent-admin -o pid=,comm=
sudo -n -u agent-admin ss -4 -H -ltnp 'sport = :15034'
```

**확인할 결과**　프로세스 확인 뒤 리슨이 없으면 정상 로그가 추가되지 않는 종료 1 관측 기록을 제시한다.

[저장된 실제 근거](../evidence/verification.md#관제의-정상실패-분기) · [답변](answers.md#b4-1-e18) · [기술 설명](explanations.md#b4-1-e18)

## B4-1-E19

**공식 질의:** 로그가 급증해 디스크가 가득 찰 위험이 있다면, 운영자가 취할 대응(단기/중기)을 설명할 수 있는가?

전용 VM에서 디스크·로그 사용량을 읽고, 저장된 디스크 84% 경고와 회전 근거를 함께 제시한다.

```bash
df -P /
sudo -n du -sh -- /var/log/agent-app
sudo -n find /var/log/agent-app -maxdepth 1 -type f -name 'monitor.log*' -printf '%s %p\n'
```

**확인할 결과**　루트 전체 사용률과 관제 로그 크기를 구별한다. 실행 중인 로그를 자르거나 지우는 시연은 생략한다.

[저장된 실제 근거](../evidence/verification.md#회전-경계와-동시-기록) · [답변](answers.md#b4-1-e19) · [기술 설명](explanations.md#b4-1-e19)
