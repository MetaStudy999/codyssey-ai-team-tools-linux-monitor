# 미션 B4-1 리눅스 시스템 관제 및 자동화 — 사용자 환경 최종 검증 보고서

- 작성 기준: 2026년 12월 17일 (한국 표준시, KST)
- 저장소: [codyssey-ai-team-tools-linux-monitor](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor)
- 실습 기준: main `4fd83c3` (PR #7 병합, 사용자 작업 트리 동기화 당시 변경 없음)
- 출처: 사용자 직접 제공 터미널 실행 기록과 위 커밋의 저장소 공식 요구사항·검증 자료
- 목적: 요구사항 수행 내역서, 필수 증거 8종, 공식 평가 19문항의 기술 근거와 답변 준비
- 판정: 사용자 환경의 필수 설치·구성·정상 실행·자동 기록 실습 증거 확보. 사용자 직접 미검증 분기는 별도 시험 근거와 구분한다. 공식 채점 및 학습자 설명 능력 인증은 아직 하지 않았다.

> **최종 로컬 수집 추가 기록.** 11:37:36~11:38:41 KST에 `main`의 `0573b1f`를 기준으로 읽기 전용 수집을 수행했다. 두 시점 모두 TCP 15034 리스너와 Agent App 프로세스가 없었다. cron 실행 명령 기록은 31→32건, 관제 로그는 30→30줄이었다. 본문 1~6절은 앞선 사용자 실습 기록이다. [최종 백업·공개 증거 목록과 8종·19문항 연결](../evidence/2026-12-17-local/README.md) · [현재 관측 및 미검증 항목](../evidence/2026-12-17-local/observations.md)

## 1. 실습 환경과 결과 요약

| 구분 | 실제 확인 |
|---|---|
| 호스트/실습 머신 | iMac의 OrbStack 전용 실습 머신 |
| 리눅스 | Ubuntu 24.04.5 LTS, x86_64 |
| 가상화 방식 | LXC(리눅스 컨테이너), PID 1은 systemd |
| 실행 권한 | 일반 관리자 콘솔에서 NoNewPrivs=0, sudo -n true 종료 0; Codex 제한 세션은 NoNewPrivs=1로 별도 구분 |
| 저장소 위치 | 사용자 홈의 codyssey-ai-team-tools-linux-monitor |
| 앱 경로 | /srv/agent-app |
| SSH(보안 원격 접속) | TCP 20022, PermitRootLogin no, 일반 계정 실제 접속 |
| 방화벽 | UFW 활성, 수신 기본 차단, TCP 20022·15034만 사용자 허용 |
| 사용자/그룹 | 역할 3계정, 공유·핵심 그룹 2개 |
| 접근 권한 | 임시 파일 실제 읽기·쓰기 정책 9/9 |
| 제공 앱 | 일반 계정으로 Boot 5/5, Agent READY, TCP 15034 |
| 자동 관제 | monitor.sh 실행 종료 0, 실제 MEM 초과 경고 및 로그 저장, cron 매분 실행 |
| 사용자 시험 | 48/48 (관제 8, 개선 6, 초기 설정 34; 모의 시험·실제 임시 파일 혼합) |
| 독립 VM 시험 | 10/10 PASS, GitHub 표준 실행기 내 별도 QEMU VM |
| 공식 제출 증거 | 8종의 사용자 터미널 기록 확보 (원본 화면·별도 로그 첨부는 미확인) |
| 공식 평가 19개 | 기능 8개 기술 근거 정리, 개념·설명 11개 답변 정리; E08도 설명 필요. 실제 공식 결과는 미확정 |

> 숫자의 의미: 서로 다른 시험을 합산하거나 19/19 공식 합격으로 표시하지 않는다. 사용자 실습의 환경 확인·실행·임시파일 테스트와 독립 VM 시험은 다른 증거다.

## 2. 변경 전 점검과 작업 보호

1. 사용자 Git main은 f756444에서 4fd83c3으로 fast-forward되어 변경 없는 상태로 확인되었다. 이후 설정은 저장소 바깥의 실습 머신 내부에서 수행하였다.
2. `bash bin/mission-4-1-install-packages.sh --services --check`: 선택 패키지 19종 모두 설치 확인. `sudo -n bash bin/mission-4-1-setup-system.sh all --check`: 변경 전 /run/sshd 디렉터리 미존재, UFW 비활성, 역할 계정 미생성 확인.
3. 별도 콘솔에서 관리자 권한과 systemd 및 netfilter 조회를 확인 후 SSH/UFW 보호 백업을 만들었다. root 전용 백업 디렉터리에 /etc/ssh, /etc/ufw, /etc/default/ufw, services.txt, ssh-units.txt, ufw-status.txt, nft-ruleset.txt 존재 확인. 이는 파일 존재 확인이며 완전 복원 성공을 보증하지 않는다.
4. SSH 설정을 수동 적용할 때 20022 리슨 확인 후 한 차례 설정을 제거하고 소켓을 재시작했으며, 이후 다시 적용하여 20022를 확인했다. LXC에서 전용 VM 자동 변경 조건을 우회하거나 스크립트를 완화하지 않았다.
5. 사용자 승인 후 sudoers(관리자 명령을 허용하는 설정) 보호 사본을 별도 저장하고 `visudo -c` 통과 확인. 계정 데이터베이스 보호 백업의 실제 생성 결과와 전체 복구 지점은 대화 기록만으로 확인되지 않았다.
6. 개인 로그인 계정명, 내부 머신명, IP 주소, 키 값, 비밀번호, SSH 개인키, 계정 해시, root 전용 백업 파일의 실제 내용은 공개 저장소의 노출을 줄이기 위해 여기서 생략한다.

## 3. 공식 제출 필수 증거 8종

아래 결과는 사용자 메시지에서 받은 실제 터미널 출력의 핵심을 발췌한 것이다. 설명을 위해 출력 여백을 정리하였다. 명령은 확인용으로 기록하며 이미 정상 실행 중인 환경에서 변경 명령을 반복하지 않는다.

### 01 — SSH 포트 설정 및 root 원격 차단

설정 파일: `/etc/ssh/sshd_config.d/00-b41-lab.conf`.
설정값: `Port 20022`, `PermitRootLogin no`. `/run/sshd`를 준비한 뒤 문법 확인, systemd 데몬 설정 다시 읽기, ssh.socket의 재시작을 수행했다.

```text
port 20022
permitrootlogin no
LISTEN 0 4096 0.0.0.0:20022
LISTEN 0 4096 [::]:20022
[PASS] SSH 20022 리슨 및 Root 원격 로그인 금지 설정 확인
```

`sudo ss -ltnp 'sport = :22'`에서는 리슨 항목이 없었고, iMac에서 일반 계정 SSH 접속 후 사용자 환경에서 SSH_CONNECTION의 목적지 포트 20022를 확인했다. Root 원격 로그인 유효 설정은 확인했으나 사용자 LXC에서 실제 Root 로그인 거부 시험은 별도 수행 기록이 없다.

### 02 — UFW 활성 및 허용 포트

```text
Status: active
Default: deny (incoming), allow (outgoing), deny (routed)
20022/tcp       ALLOW IN  Anywhere
15034/tcp       ALLOW IN  Anywhere
20022/tcp (v6)  ALLOW IN  Anywhere (v6)
15034/tcp (v6)  ALLOW IN  Anywhere (v6)
[PASS] UFW 기본 수신 차단 및 20022/15034 TCP 사용자 허용 규칙 확인
```

iMac에서 앱 포트 15034 접속 성공. 15035의 임시 리스너를 만든 차단 시험에서는 먼저 두 포트 모두 시간이 초과되었다. 이후 iMac의 15034 성공은 확인했으나 15035 재시험은 하지 않았다. 따라서 둘의 차등 차단 여부는 독립 VM V03 증거를 참고하며 사용자 환경에서 인과관계를 확정하지 않는다. IPv6는 허용 설정만 확인했다.

### 03 — 역할 계정 및 그룹

```text
uid=1000(agent-admin) gid=1002(agent-admin) groups=1002(agent-admin),1000(agent-common),1001(agent-core)
uid=1001(agent-dev) gid=1003(agent-dev) groups=1003(agent-dev),1000(agent-common),1001(agent-core)
uid=1002(agent-test) gid=1004(agent-test) groups=1004(agent-test),1000(agent-common)
agent-common:x:1000:agent-admin,agent-dev,agent-test
agent-core:x:1001:agent-admin,agent-dev
[PASS] 3개 계정 및 2개 역할 그룹의 구성원 확인
```

### 04 — 디렉터리, 소유자 및 접근 제어 목록 (ACL)

```text
2750 agent-admin agent-common /srv/agent-app
2770 agent-admin agent-common /srv/agent-app/upload_files
2770 agent-admin agent-core   /srv/agent-app/api_keys
2770 agent-admin agent-core   /var/log/agent-app
750  agent-dev   agent-core   /srv/agent-app/bin/monitor.sh
```

세 작업 디렉터리에서 `getfacl -p`로 기본 권한 default:user::rwx, default:group::rwx, default:other::--- 및 setgid 플래그를 확인했다.

| 실제 임시파일 읽기·쓰기 시험 | agent-admin | agent-dev | agent-test |
|---|---|---|---|
| upload_files | 허용 | 허용 | 허용 |
| api_keys | 허용 | 허용 | 거부 |
| /var/log/agent-app | 허용 | 허용 | 거부 |

9/9 기대 정책과 일치. 사용자 환경에서 monitor.sh는 agent-admin 실제 실행 및 권한 표시를 확인했으며 agent-test의 직접 실행 거부는 독립 VM의 권한 시험으로 구분한다.

### 05 — 시작 점검 5단계 및 Agent READY

제공 ZIP 데이터 오류 없음, file 명령으로 ELF 64-bit x86-64 실행 파일 확인.
환경 설정 계약: AGENT_HOME=/srv/agent-app, AGENT_PORT=15034, AGENT_UPLOAD_DIR=/srv/agent-app/upload_files, AGENT_KEY_PATH=/srv/agent-app/api_keys/t_secret.key, AGENT_LOG_DIR=/var/log/agent-app. 공식 키 경로와 제공 바이너리 간 호환 처리는 start-agent.sh를 사용하며 키 값은 기록하지 않는다.

```text
[1/5] Checking User Account           [OK]
[2/5] Verifying Environment Variables [OK]
[3/5] Checking Required Files         [OK]
[4/5] Checking Port Availability      [OK]
[5/5] Verifying Log Permission        [OK]
All Boot Checks Passed!
Agent READY
2026-12-17 11:02:41,022 [INFO] Agent listening at port 15034
```

실행: `sudo -n -u agent-admin /srv/agent-app/bin/start-agent.sh`.
PID 10501이 0.0.0.0:15034에서 리슨함을 확인했다. 앱을 루트로 실행하지 않았다.

### 06 — monitor.sh 실제 실행

처음에는 UFW 조회 권한 부족으로 상태가 UNKNOWN(확인 불가)이었다. 방화벽 자체는 활성 상태였다.
사용자 승인 후 sudoers에 `agent-admin ALL=(root) NOPASSWD: /usr/sbin/ufw status` 한 명령만 등록했다. 일반 관리자 권한 전체를 주지 않았으며 `visudo -c`와 `sudo -l -U agent-admin`으로 확인했다.

```text
[OK] Agent process found
[OK] Agent LISTEN port 15034 (PID:10501)
[OK] UFW active
CPU: 5.45%
MEM: 14.29%
DISK_USED: 2%
[WARNING] MEM 14.29033097% > 10%
[2026-12-17 11:12:02] PID:10501 CPU:5.45% MEM:14.29% DISK_USED:2%
[INFO] Log appended: /var/log/agent-app/monitor.log
0
```

위 경고는 실제 메모리 측정값이 공식 경고 기준 10%를 초과해서 발생한 것이다. 경고 상태에서도 기록이 완료되어 정상 종료 0이었다. CPU 20%, 메모리 10%, 디스크 80% 초과를 경고하며 프로그램 장애와 구분한다.

### 07 — 지정 형식의 로그 누적 및 10MB 관리

사용자 대화에서 서로 다른 시점에 확인된 로그(연속된 최종 3줄임을 의미하지 않음):

```text
[2026-12-17 11:04:57] PID:10501 CPU:3.71% MEM:13.91% DISK_USED:2%
[2026-12-17 11:07:02] PID:10501 CPU:1.96% MEM:15.36% DISK_USED:2%
[2026-12-17 11:12:02] PID:10501 CPU:5.45% MEM:14.29% DISK_USED:2%
```

시간·PID(프로세스 식별 번호)·CPU·메모리·디스크 사용률을 일정 형식으로 기록했다. 별도의 실제 임시 파일에서 로그 추가/권한, 정확한 10MB 경계, 최대 10개 보존, 동시 추가, 심볼릭 링크 거부 시험 모두 PASS. 운영 로그 강제 확대는 하지 않았다.

### 08 — cron 매분 실행 및 자동 증가

```cron
* * * * * AGENT_HOME=/srv/agent-app /srv/agent-app/bin/monitor.sh
```

cron 활성화 및 시작, agent-admin 일정 등록. `wc -l /var/log/agent-app/monitor.log` 확인 후 65초 기다려 1→2줄 증가와 11:07:02의 새 표본을 확인했다. cron 실행 저널 원문을 따로 받지는 않았다.

## 4. 공식 평가 19문항별 증거 및 설명

아래 질문은 [공식 평가 원문](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/blob/4fd83c3/docs/evaluation/criteria.md)의 순서와 내용을 그대로 유지했다. E01~E08은 구현·실행 증거 중심, E09~E19는 설명 및 확장 사고 중심으로 구분한다. E08에는 작동 방식 설명도 포함된다. 문서에 답변이 있다고 학습자가 이해하여 설명하거나 평가자가 합격 판정한 것으로 간주하지 않는다.

### E01. SSH 포트가 20022로 변경되었고, Root 원격 접속이 차단되었는가?

- **증거 상태:** 설정 및 실제 일반계정 접속 확인
- **근거·평가 답변:** `sshd -t`, `sshd -T`, `ss`: 20022 IPv4/IPv6 리슨, 22 미리슨, `PermitRootLogin no`. iMac에서 일반 계정 접속 성공(SSH_CONNECTION의 서버 포트 20022).
- **검증 범위:** 사용자 환경에서 root 접속 거부 자체를 시도한 기록은 없음. 독립 VM V02에서 실제 Root 거부 확인.
- [기존 평가 해설](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/blob/4fd83c3/docs/evaluation/answers.md#b4-1-e01)

### E02. 방화벽이 활성화되어 있고(택1: UFW 또는 firewalld), 20022/tcp와 15034/tcp만 허용되는가?

- **증거 상태:** 설정 및 앱 포트 외부 접속 확인
- **근거·평가 답변:** `ufw status verbose`, `ufw show added`: 활성, 수신 기본 거부, 송신 허용, TCP 20022·15034만 사용자 허용(IPv4/IPv6). iMac에서 15034 접속 성공.
- **검증 범위:** 15035 리스너 시험에서 15034도 동시에 시간 초과였으므로 사용자 환경의 차단 원인 분리 확인은 제한적. 독립 VM V03의 15035 차단 증거를 별도 활용. IPv6는 규칙만 확인.
- [기존 평가 해설](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/blob/4fd83c3/docs/evaluation/answers.md#b4-1-e02)

### E03. agent-admin/dev/test 계정과 agent-common/core 그룹이 요구사항대로 구성되어 있는가?

- **증거 상태:** 사용자 환경 실측 확인
- **근거·평가 답변:** `id` 및 `getent group`: common 세 계정, core admin/dev. 임시 실제 파일에 읽기·쓰기 허용/거부 9/9 확인.
- **검증 범위:** 역할별 실제 권한 시험 기록은 §3-04.
- [기존 평가 해설](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/blob/4fd83c3/docs/evaluation/answers.md#b4-1-e03)

### E04. 앱이 Boot Sequence 5단계 [OK]를 통과하고 “Agent READY”가 출력되는가?

- **증거 상태:** 사용자 환경 실측 확인
- **근거·평가 답변:** agent-admin으로 제공 x86_64 앱 시작 후 Boot 5/5 [OK], Agent READY, 0.0.0.0:15034의 PID 10501 확인.
- **검증 범위:** 실습 키 값은 문서에 기록하지 않음.
- [기존 평가 해설](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/blob/4fd83c3/docs/evaluation/answers.md#b4-1-e04)

### E05. monitor.sh가 프로세스/포트 상태를 점검하고, 비정상 상태에서 exit 1로 종료되는가?

- **증거 상태:** 정상 실측 / 실패 분기 별도 시험
- **근거·평가 답변:** agent-admin 실행으로 프로세스와 실제 리슨 소유 PID 10501 일치, 종료 0. `main`, `find_app_pids`, `find_listener_pid`, `fail_health` 확인.
- **검증 범위:** 실제 앱을 중단해 exit 1을 확인한 사용자 환경 기록은 없음. 기존 격리 정상/실패 시험 및 자동시험을 근거로 사용. 독립 VM V10은 앱 종료 후 리슨 해제를 확인.
- [기존 평가 해설](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/blob/4fd83c3/docs/evaluation/answers.md#b4-1-e05)

### E06. /var/log/agent-app/monitor.log가 지정 포맷으로 누적 기록되는가?

- **증거 상태:** 사용자 환경 실측 확인
- **근거·평가 답변:** 지정 시간/PID/CPU/MEM/DISK 포맷으로 `/var/log/agent-app/monitor.log` 기록. 실제 11:04:57, 11:07:02, 11:12:02 기록.
- **검증 범위:** §3-06·07.
- [기존 평가 해설](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/blob/4fd83c3/docs/evaluation/answers.md#b4-1-e06)

### E07. cron 매분 실행으로 monitor.log가 자동 증가하는가?

- **증거 상태:** 사용자 환경 실측 확인
- **근거·평가 답변:** agent-admin crontab에 매분 일정 등록, cron 활성화, 65초 대기 후 실제 로그 1→2줄 증가.
- **검증 범위:** 별도 cron 실행 저널 원문은 사용자 대화에 미제공. 독립 VM V08에도 실측 근거 존재.
- [기존 평가 해설](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/blob/4fd83c3/docs/evaluation/answers.md#b4-1-e07)

### E08. monitor.log 용량 관리(10MB/10개)가 설정되어 있고 동작을 설명할 수 있는가?

- **증거 상태:** 실제 임시파일 시험 확인 / 설명 준비
- **근거·평가 답변:** 10MB = 10,000,000바이트, 활성 1개 + 이전 9개. 정확 경계, 회전 및 파일 유지, 동시 기록과 링크 거부 시험 PASS.
- **검증 범위:** 실제 운영 로그를 인위적으로 크게 만들지는 않음. 아래 E12 설명을 직접 말하는 평가는 남음.
- [기존 평가 해설](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/blob/4fd83c3/docs/evaluation/answers.md#b4-1-e08)

### E09. monitor.sh에서 프로세스 식별(pgrep/ps 등)과 포트 확인(ss/netstat 등)에 사용한 명령과 선택 이유를 설명할 수 있는가?

- **증거 상태:** 설명 준비
- **근거·평가 답변:** `ps -u agent-admin -o pid=`로 실행 계정의 PID 후보를 얻고 `readlink /proc/PID/exe`가 실제 제공 앱 경로인지 확인한다. `ss -4 -H -ltnp`로 TCP 리슨 주소와 소켓을 소유한 PID를 대조한다. 프로세스 이름만 검색하거나 다른 앱이 같은 포트를 쓰는 경우의 오판을 줄인다.
- **검증 범위:** `find_app_pids`, `find_listener_pid`, `main`.
- [기존 평가 해설](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/blob/4fd83c3/docs/evaluation/answers.md#b4-1-e09)

### E10. CPU/MEM/DISK 값을 어떤 방식으로 추출/파싱했고, 로그 포맷을 왜 그 형태로 고정했는지 설명할 수 있는가?

- **증거 상태:** 설명 준비
- **근거·평가 답변:** CPU는 `/proc/stat`을 1초 간격으로 두 번 읽어 전체 증가량과 유휴+I/O 대기 증가량의 차이 비율을 계산한다. 메모리는 `/proc/meminfo`의 (MemTotal−MemAvailable)/MemTotal×100, 디스크는 `df -P /`의 루트 파일시스템 사용률이다. CPU/MEM은 소수 둘째 자리, 디스크는 정수로 표시하고 시간·PID를 동일하게 기록해 비교 및 자동 분석하기 쉽다.
- **검증 범위:** `cpu_sample`, `cpu_percent`, `mem_percent`, `disk_percent`, `main`. 측정값은 리눅스 환경이 노출하는 시스템 수치이지 앱 단독 사용률이 아니다.
- [기존 평가 해설](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/blob/4fd83c3/docs/evaluation/answers.md#b4-1-e10)

### E11. 소유자(agent-dev)와 실행자(agent-admin, cron) 권한 정책을 어떻게 만족시켰는지(소유/그룹/권한) 설명할 수 있는가?

- **증거 상태:** 설명 준비
- **근거·평가 답변:** `agent-dev:agent-core:750`은 소유자 읽기·쓰기·실행, 그룹 읽기·실행, 기타 사용자 권한 없음이다. agent-admin은 core 그룹에 속하므로 실행하고 cron에서도 같은 계정으로 실행한다. agent-test는 core에 속하지 않는다. UFW 조회는 승인된 단일 명령으로만 sudo 허용했다.
- **검증 범위:** 실제 `stat`, `id`, `sudo -l -U agent-admin`, cron 기록.
- [기존 평가 해설](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/blob/4fd83c3/docs/evaluation/answers.md#b4-1-e11)

### E12. 용량 기반 로그 관리(10MB/10개)를 어떤 방식(logrotate/스크립트)으로 구현했는지 설명할 수 있는가?

- **증거 상태:** 설명 준비
- **근거·평가 답변:** Bash `append_log`가 `flock`으로 동시 기록을 잠근다. 기존 크기+새 줄(줄바꿈 포함)이 10,000,000바이트를 초과할 경우 .9를 삭제하고 .8→.9 … .1→.2, monitor.log→.1 순으로 이동한다. 새 monitor.log에 한 줄을 추가한다. 정확히 한도와 같으면 회전하지 않으며 총 10개 이하를 유지한다.
- **검증 범위:** 실제 임시 파일 회전·보존·동시 기록·심볼릭 링크 거부 시험.
- [기존 평가 해설](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/blob/4fd83c3/docs/evaluation/answers.md#b4-1-e12)

### E13. SSH 포트 변경과 Root 접속 차단이 왜 보안에 효과적인지 위협 모델 관점에서 설명할 수 있는가?

- **증거 상태:** 설명 준비
- **근거·평가 답변:** 기본 포트 22를 20022로 바꾸면 기본 포트만 노리는 무작위 탐색과 잡음을 줄일 수 있지만 인증 보안 자체를 대체하지 못한다. Root 원격 로그인 금지는 최고 권한 계정에 직접 로그인하는 경로를 차단하여 위험을 줄인다. 일반 계정 인증 및 필요한 경우에만 권한 상승을 사용하고, 방화벽과 강한 인증을 함께 적용해야 한다.
- **검증 범위:** SSH의 유효 설정, 실제 일반계정 접속, 독립 VM root 거부.
- [기존 평가 해설](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/blob/4fd83c3/docs/evaluation/answers.md#b4-1-e13)

### E14. api_keys와 로그 디렉토리를 agent-core로 제한한 이유를 “최소 권한 원칙”으로 설명할 수 있는가?

- **증거 상태:** 설명 준비
- **근거·평가 답변:** 최소 권한 원칙(Least Privilege)은 각 역할에 업무상 필요한 권한만 주는 것이다. 세 계정은 공유 업로드만 함께 쓰고 키 및 운영 로그는 core의 두 계정만 접근하도록 제한하여 비밀 노출과 불필요한 변경을 줄인다. setgid로 새 항목의 그룹을 상속시키고 기본 접근 제어 목록(ACL)으로 새 항목에 접근 정책을 적용한다.
- **검증 범위:** 실제 역할별 파일 읽기/쓰기 9/9.
- [기존 평가 해설](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/blob/4fd83c3/docs/evaluation/answers.md#b4-1-e14)

### E15. “경고는 출력하되 종료하지 않는 항목”(방화벽 비활성/임계치 초과)을 분리한 운영상의 이유를 설명할 수 있는가?

- **증거 상태:** 설명 준비
- **근거·평가 답변:** 프로세스나 포트 오류는 서비스 정상 여부를 확인할 수 없어 종료 1로 처리한다. UFW 비활성 또는 임계값 초과는 장애 가능성과 위험을 알려주지만 기록 자체를 중단하면 변화 추세를 잃는다. 따라서 경고 후 계속 기록한다. 측정/기록 실패는 별도 종료 2로 구분한다. CPU 20%, MEM 10%, DISK 80%와 정확히 같을 때는 경고하지 않는다.
- **검증 범위:** 실제 MEM 초과 경고 후 종료 0 및 로그 저장. UFW 조회 불가 상태와 활성 상태 모두 관측. UFW 비활성 분기는 모의 시험/별도 전용 VM 증거.
- [기존 평가 해설](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/blob/4fd83c3/docs/evaluation/answers.md#b4-1-e15)

### E16. 리다이렉션 기호 `>` 와 `>>` 차이를 설명하고, 로그 누적에 `>>`가 필요한 이유를 설명할 수 있는가?

- **증거 상태:** 설명 준비
- **근거·평가 답변:** `>`는 기존 파일을 비우고 새 내용으로 덮어쓴다. `>>`는 기존 내용을 보존하여 끝에 추가한다. 관제에서는 시간순 이력을 남겨야 하므로 `printf ... >> "$log"`로 누적한다.
- **검증 범위:** `append_log`의 실제 코드 및 여러 시점의 로그.
- [기존 평가 해설](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/blob/4fd83c3/docs/evaluation/answers.md#b4-1-e16)

### E17. 모니터링 대상이 웹 서버(Nginx 등)로 바뀐다면, monitor.sh에서 바꿔야 할 핵심 포인트(프로세스/포트/로그/임계값)를 설명할 수 있는가?

- **증거 상태:** 설명 준비
- **근거·평가 답변:** Nginx 등으로 바뀌면 대상 계정·실행 파일 경로와 프로세스 식별 규칙, 실제 설정된 리슨 포트와 주소, 소켓 소유 PID 확인, 로그 저장 경로와 소유권, 자원·경고 임계값을 서비스 기준에 맞춘다. 가능하면 HTTP 상태 확인도 추가하고 기존 회전·잠금·오류 처리 정책을 유지한다.
- **검증 범위:** 확장 설계 설명이며 현재 앱을 Nginx로 교체한 것은 아님.
- [기존 평가 해설](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/blob/4fd83c3/docs/evaluation/answers.md#b4-1-e17)

### E18. “프로세스는 살아있는데 포트가 안 열리는 상황”을 발견했다면, 원인 후보와 확인 순서를 설명할 수 있는가?

- **증거 상태:** 설명 준비
- **근거·평가 답변:** 먼저 `ps`로 기대한 프로세스인지, `ss -ltnp`로 기대 포트·주소와 소켓 소유 PID를 확인한다. 앱 로그·설정에서 시작 실패, 초기화 지연, 포트 충돌, 잘못된 주소 바인딩을 확인한다. 리슨 정상이라면 클라이언트에서 접속하고 방화벽/라우팅/대기열을 구분해 진단한다. 현재 사례의 시간 초과 원인은 단정하지 않는다.
- **검증 범위:** 실제 15034 최초 시간 초과, 이후 Mac에서 접속 성공. `ss`에서 Recv-Q 2/Send-Q 1 관찰.
- [기존 평가 해설](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/blob/4fd83c3/docs/evaluation/answers.md#b4-1-e18)

### E19. 로그가 급증해 디스크가 가득 찰 위험이 있다면, 운영자가 취할 대응(단기/중기)을 설명할 수 있는가?

- **증거 상태:** 설명 준비
- **근거·평가 답변:** 단기에는 `df -h`, `du`, `stat`으로 사용량과 증가 원인을 파악하고 보존 의무를 확인한 뒤 안전하게 회전·압축·보관한다. 운영 중인 파일을 무조건 삭제하거나 무작정 늘리지 않는다. 중기에는 보존 기간과 최대 크기, 경고·중앙 로그 저장, 성장률 기반 용량 계획을 마련한다. 현재 코드는 활성·이전 관제 로그 최대 10개로 약 100MB를 관리하지만 다른 파일은 제한하지 않는다.
- **검증 범위:** 용량 회전 시험. 별도 시간 기반 보존은 선택 과제이며 사용자 환경 직접 실행 확인은 없음.
- [기존 평가 해설](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/blob/4fd83c3/docs/evaluation/answers.md#b4-1-e19)

## 5. 시험 증거와 판정 분리

| 시험 | 횟수/결과 | 확인 내용 및 한계 |
|---|---|---|
| 사용자 패키지 확인 | 19/19 | 선택 패키지 설치 확인 |
| 사용자 monitor-test.sh | 8/8 | 리스너 PID·임계값·UFW 모의 시험, 실제 임시 파일 기록·권한 및 회전/보존/동시성/링크 차단 |
| 사용자 improvement-test.sh | 6/6 | 환경 구성 및 상태 코드 전달 |
| 사용자 system-setup-test.sh | 34/34 | 모의·읽기 전용 시험, 실제 설정 변경 없음 |
| 독립 Ubuntu VM | 10/10 | V01~V10 실제 설치 및 설정·접속·앱·관제·cron·회전·앱 종료 |
| 병합 후 GitHub 자동 품질 시험 | 50/50 | 사용자 환경의 물리 접속을 대신하지 않는 별도 자동시험 |
| 직접 ACL 실제 파일 시험 | 9/9 | 역할별 실제 허용/거부 |
| 사용자 환경 통합 조회 | SSH/UFW/계정 3영역 PASS | 2026-12-17 최종 all --check 출력 기준 |
| iMac → 앱 15034 | 실제 성공 | 마지막 macOS nc 접속 출력 기준 |

독립 검증: [독립 VM 보고서](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/blob/4fd83c3/docs/evidence/2026-12-17-independent-vm.md), [독립 VM 통합 성공 로그](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/actions/runs/49919749954), [병합 후 GitHub 검사](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/actions/runs/49940402308), [이전 전용 VM 기능 검증](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/blob/4fd83c3/docs/evidence/verification.md).

## 6. 제출 및 인수 상태

- **요구사항 수행 내역서:** 본 문서. 사용자 직접 실습 증거 8종을 정리했다. 제출 기관 요구 형식 및 원본 캡처 첨부 여부는 따로 확인한다.
- **자동화 스크립트:** [bin/monitor.sh](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/blob/4fd83c3/bin/monitor.sh) — 필수 제출 소스. 저장소 검증 기준 원본 사용.
- **보조 코드:** [bin/start-agent.sh](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/blob/4fd83c3/bin/start-agent.sh), [deploy/agent-admin.crontab](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/blob/4fd83c3/deploy/agent-admin.crontab), [bin/mission-4-1-setup-system.sh](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/blob/4fd83c3/bin/mission-4-1-setup-system.sh).
- **공식 자료:** [미션 요구사항](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/blob/4fd83c3/docs/mission.md), [평가 원문](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/blob/4fd83c3/docs/evaluation/criteria.md), [평가 추적표](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/blob/4fd83c3/docs/evaluation/traceability.md), [기존 제출 초안](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/blob/4fd83c3/docs/submission/final-report.md).

### 완료 상태와 남은 제한

1. 사용자 환경 설치·보안 구성·접근 권한·앱 실제 구동·관제·cron 자동 누적 및 iMac→15034 접속까지의 제공 증거를 정리했다.
2. 사용자 환경에서 Root 실제 인증 거부, UFW의 제3 포트 차단과 정상 포트 동시 대조, 앱 중단 후 monitor.sh 종료 1, 실제 운영 로그 강제 회전, 별도 IPv6 접속, 장기 실행과 재부팅 후 서비스 유지, 전체 백업 복원은 모두 직접 확인된 것으로 표시하지 않는다. 기존 격리/독립 시험 근거가 있는 부분은 구분하여 활용한다.
3. 제공 앱은 직접 실행으로 관찰했으며 지속 실행 서비스 등록 또는 재부팅 자동 시작을 당연히 보장하지 않는다. cron만 매분 자동 등록을 확인했다. 미션 범위를 넓혀 정상 상태를 변경하지 않는다.
4. 사용자 출력은 대화에 제공된 관측이며, 이 보고서 작성 과정에서 해당 PC를 직접 원격 실행하거나 원본 증거 파일을 독립 수집한 것이 아니다. 공식 평가 점수 및 사용자 설명 능력은 실제 평가 과정에서 확정한다.
5. 충분한 증거가 이미 확보된 실습을 반복하지 않고 현재 상태를 문서화하였다. 이 보고서의 저장소 반영은 문서 추가와 관련 안내 갱신에 한정한다. 앱·관제 코드·실습 머신 설정을 추가 변경하지 않는다.
