# 미션 B4-1 요구사항 수행 내역서 (제출용 초안)

> **2026-12-17 갱신 안내:** 사용자 실습 기록이 추가되었다. 최신 제출용 문서는 [2026-12-17 사용자 환경 최종 검증 보고서 및 평가 19문항](final-report-user-environment-20261217.md)를 사용한다. 아래는 2026-12-16 기준의 역사적 초안으로 보존한다.

- 미션: B4-1 리눅스 시스템 관제 및 자동화(Linux Monitor)
- 대상 버전: [main 병합 커밋 5982fab](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/commit/5982fab724bd5efa9c358655f85e775d3810d7fe)
- 작성 기준: 2026-12-16
- 제출자 및 직접 실습 환경: 학습자가 실제 확인 후 기재한다.
- 구분: 기술 검증 기록을 근거로 정리한 제출용 문서이며, 학습자 직접 재현·공식 채점은 미확인이다.

공식 [미션 §2](../mission.md#2-최종-결과물)에 따른 제출물은 이 요구사항 수행 내역서와 [monitor.sh 소스코드](../../bin/monitor.sh) 두 가지다. 실제 제출 파일 형식과 업로드 방법은 평가기관의 안내를 우선한다.

## 1. 수행 목표와 구현 범위

서버 장애 시 보안 정책, 실행 프로세스, TCP 리슨 포트, CPU·메모리·디스크 사용률을 시간순으로 확인하도록 Bash 자동 점검을 구성했다. 관제는 일반 계정으로 동작하며 매분 로그를 누적한다.

| 기능 | 구현·설정 기준 |
|---|---|
| 원격 접속 보안 | OpenSSH TCP 20022, Root 원격 접속 금지 |
| 방화벽 | UFW 활성, 수신 TCP 20022·15034 허용, 나머지 기본 거부 |
| 역할과 권한 | agent-admin/dev/test, agent-common/core, ACL |
| 앱 실행 | 비루트 agent-admin, 제공 앱 Boot 5단계, TCP 15034 |
| 상태 확인 | 프로세스 경로와 실제 리슨 소유 PID 일치, 실패 시 종료 1 |
| 자원 경고 | CPU >20%, MEM >10%, DISK_USED >80%; 경고 후 기록 계속 |
| 기록 관리 | /var/log/agent-app/monitor.log, 10,000,000바이트/최대 10개, 잠금 |
| 자동 실행 | agent-admin cron 매분, 수동과 자동 실행 구분 |

[시스템 구성도와 함수 책임](../architecture/design.md) · [상세 공식 요구사항](../mission.md) · [평가 추적표](../evaluation/traceability.md).

## 2. 시험 환경과 검증 범위

| 구분 | 환경·버전 | 실제 결과 |
|---|---|---|
| 전용 VM 시험 | 2026-12-12, Ubuntu 24.04.5 LTS x86_64, 커널 6.8.0-155-generic, [소스 1a40d2c6](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/commit/1a40d2c69cd187250b7e406920152463ae8ddf8d) | 11 PASS, 0 FAIL |
| 공식 문항 기술 시험 | 위 전용 VM 및 기존 격리 시험 | E01~E08, 8 PASS. E09~E19 학습자의 설명·시연 미확인 |
| 개발 브랜치 개선 | [GitHub Actions #2](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/actions/runs/49628682047) | 8 + 6 + 2 = 16 PASS |
| 병합 후 재검증 | [GitHub Actions main #4](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/actions/runs/49631987702), 5982fab | 16 PASS, 성공 |
| 사용자 환경 및 공식 평가 | 사용자 직접 실습·설명·시연 | NOT_VERIFIED |

위 분모는 각각 다른 시험 범위이므로 합산하여 공식 평가 점수로 사용하지 않는다. 전용 VM은 일반 운영 호스트와 분리되었고, GitHub 시험은 실제 제공 앱이나 사용자 VM을 재검증하지 않는다.

## 3. 요구사항 수행 내역 및 필수 증거 8종

아래 명령은 당시 검증 스크립트의 설정·조회 단계와 원본 기록을 정리한 것이다. 이미 운영 중인 장비에서 그대로 실행해 설정을 덮어쓰지 않는다. 재현은 승인 전용 VM에서만 [운영 안내](../operations.md)를 따른다.

### 01. SSH 포트·Root 원격 접속 차단

- 설정: Port 20022, PermitRootLogin no.
- 확인 명령: `sshd -t`, `sshd -T`, `ss -ltnp 'sport = :20022'`; 별도 클라이언트에서 일반 계정 접속과 Root 거부 확인.
- 기존 전용 VM 관측: 일반 계정 접속 성공, Root 거부.

```text
port 20022
permitrootlogin no
root@192.0.2.1: Permission denied (publickey).
PASS T02/E01 SSH 20022 non-root success and root denied
```

[증거 원본](../evidence/verification.md#ssh-20022-및-root-접속-차단).

### 02. 방화벽 활성 및 필요한 포트 허용

- 설정: UFW 수신 기본 거부, 송신 허용, 필요한 TCP 20022·15034 허용.
- 확인 명령: `ufw status verbose`; 별도 클라이언트에서 두 포트 연결과 제3 포트 차단 확인.
- 기존 전용 VM 관측: UFW 활성, 15035에 리스너가 존재해도 접속 차단.

```text
Status: active
Default: deny (incoming), allow (outgoing), disabled (routed)
20022/tcp                 ALLOW IN    Anywhere
15034/tcp                 ALLOW IN    Anywhere
20022/tcp (v6)            ALLOW IN    Anywhere (v6)
15034/tcp (v6)            ALLOW IN    Anywhere (v6)
PASS T03/E02 UFW permits SSH and app, denies a reachable third TCP port
```

[증거 원본](../evidence/verification.md#ufw-허용차단).

### 03. 계정 3개와 그룹 2개

| 계정 | 역할 | 그룹 |
|---|---|---|
| agent-admin | 앱 관리·관제 실행·cron | agent-common, agent-core |
| agent-dev | 개발·운영 | agent-common, agent-core |
| agent-test | 테스트, 공유 영역 사용 | agent-common |

- 확인 명령: `id agent-admin`, `id agent-dev`, `id agent-test`, `getent group agent-common`, `getent group agent-core`.

```text
uid=1001(agent-admin) gid=1003(agent-admin) groups=1003(agent-admin),1001(agent-common),1002(agent-core)
uid=1002(agent-dev) gid=1004(agent-dev) groups=1004(agent-dev),1001(agent-common),1002(agent-core)
uid=1003(agent-test) gid=1005(agent-test) groups=1005(agent-test),1001(agent-common)
```

[증거 원본](../evidence/verification.md#계정권한-및-앱-부트).

### 04. 디렉터리 구조와 접근 제어 목록(ACL)

| 경로 | 그룹 | 관측된 접근 정책 |
|---|---|---|
| /srv/agent-app/upload_files | agent-common | 세 계정 읽기·쓰기 허용 |
| /srv/agent-app/api_keys | agent-core | 개발·운영 허용, 테스트 계정 거부 |
| /var/log/agent-app | agent-core | 개발·운영 허용, 테스트 계정 거부 |
| /srv/agent-app/bin/monitor.sh | agent-core | 소유자 agent-dev, 750, 실행자 agent-admin |

- 확인 명령: `getfacl -cp` (위 디렉터리별), `stat -c '%U:%G:%a %n' /srv/agent-app/bin/monitor.sh`.
- 기존 전용 VM 관측:

```text
ALLOW agent-test read/write /srv/agent-app/upload_files
DENY agent-test read/write /srv/agent-app/api_keys
DENY agent-test read/write /var/log/agent-app
agent-dev:agent-core:750 /srv/agent-app/bin/monitor.sh
```

[증거 원본](../evidence/verification.md#계정권한-및-앱-부트). 비밀 키 값은 제출 자료에 넣지 않는다.

### 05. 제공 앱 Boot Sequence 5단계와 READY

환경 변수 및 값:

| 변수 | 값 |
|---|---|
| AGENT_HOME | /srv/agent-app |
| AGENT_PORT | 15034 |
| AGENT_UPLOAD_DIR | /srv/agent-app/upload_files |
| AGENT_KEY_PATH | /srv/agent-app/api_keys/t_secret.key |
| AGENT_LOG_DIR | /var/log/agent-app |

`bin/start-agent.sh`는 공식 키 파일 경로를 검증한 후 제공 앱에 필요한 디렉터리 방식으로 넘긴다. 상대 링크 secret.key → t_secret.key로 키 중복을 피한다. `ss -4 -H -ltnp 'sport = :15034'`와 부트 기록을 대조했다.

```text
[1/5] Checking User Account               [OK]
[2/5] Verifying Environment Variables     [OK]
[3/5] Checking Required Files             [OK]
[4/5] Checking Port Availability          [OK]
[5/5] Verifying Log Permission            [OK]
Agent READY
```

[부트·실행 명령 및 호환 처리](../evidence/verification.md#공식-키-파일을-사용한-앱-실행).

### 06. monitor.sh 프로세스·포트·자원·경고

- 실행 계정: agent-admin. 관제는 실제 실행 파일과 포트 소유 PID가 일치하는지 검사한다.
- 명령 및 원천: `ps`, `readlink` 및 /proc/PID/exe, `ss`, /proc/stat, /proc/meminfo, `df -P /`.
- 기존 전용 VM 출력 일부:

```text
[OK] Agent process found
[OK] Agent LISTEN port 15034 (PID:1576)
[WARNING] UFW inactive
[2026-12-12 05:04:27] PID:1576 CPU:49.07% MEM:19.18% DISK_USED:12%
[OK] UFW active
[WARNING] CPU 46.91943128% > 20%
[WARNING] MEM 42.02160614% > 10%
[WARNING] DISK_USED 84% > 80%
[2026-12-12 05:05:32] PID:1576 CPU:46.92% MEM:42.02% DISK_USED:84%
```

앱·포트 실패는 종료 1, 측정·기록 오류는 종료 2, 경고만 발생하고 기록이 성공한 경우 정상 종료 0이다. [관제 증거](../evidence/verification.md#관제-출력과-자원-경고) · [실패 분기](../evidence/verification.md#관제의-정상실패-분기).

### 07. 지정 로그 누적과 용량 관리

- 확인 명령: `tail -n 3 /var/log/agent-app/monitor.log`, `stat`. 회전 경계 시험은 실제 임시 파일에서 별도 수행했다.
- 기존 전용 VM에서 저장한 3줄(UTC):

```text
[2026-12-12 05:04:27] PID:1576 CPU:49.07% MEM:19.18% DISK_USED:12%
[2026-12-12 05:05:32] PID:1576 CPU:46.92% MEM:42.02% DISK_USED:84%
[2026-12-12 05:06:06] PID:1576 CPU:10.50% MEM:17.97% DISK_USED:12%
```

기존 격리 시험에서 정확히 10,000,000바이트에서는 회전을 보류하고, 다음 추가가 한도를 넘을 때 회전하며, 활성 파일 포함 10개 유지 및 두 동시 추가 성공을 확인했다. [로그 회전 원본](../evidence/verification.md#회전-경계와-동시-기록).

### 08. cron 매분 자동 실행과 로그 증가

- 지정 일정: `deploy/agent-admin.crontab`.
- 조회 명령: `crontab -u agent-admin -l`, `journalctl -u cron`, `wc -l` 및 `tail` (관제 로그).
- 기존 전용 VM 실측:

```text
* * * * * AGENT_HOME=/srv/agent-app /srv/agent-app/bin/monitor.sh
cron started 2026-12-12T05:05:50Z, lines 2 -> 3, wait 17 seconds
2026-12-12T05:06:01+00:00 b41-disposable-lab CRON[2321]: (agent-admin) CMD (AGENT_HOME=/srv/agent-app /srv/agent-app/bin/monitor.sh)
PASS T10/E07 real agent-admin cron append within 120 seconds
```

등록 후 첫 분 경계에서 17초 내 자동 추가를 관측했으며, 사용자 VM에서의 재현 여부는 별도 기록한다. [기존 실측 원본](../evidence/verification.md#매분-cron과-관제-로그).

## 4. 핵심 소스코드 및 최종 제출 목록

| 필수 제출물 | 파일 | 확인 |
|---|---|---|
| 요구사항 수행 내역서 1개 | 본 문서 final-report.md | 기존 검증 증거 8종 및 명령 정리 완료 |
| 자동화 스크립트 소스코드 | [bin/monitor.sh](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/blob/5982fab724bd5efa9c358655f85e775d3810d7fe/bin/monitor.sh) | main 병합 시 검증된 원본, Git blob SHA: 4575ff92b5f4861591b4e8de962434cb12186caa |

보조 자료: [실행 스크립트](../../bin/start-agent.sh), [cron 설정](../../deploy/agent-admin.crontab), [원본 증거](../evidence/verification.md), [현행 자동 검증](../evidence/improvement-verification.md), [발표·평가 최종 점검](presentation-review.md). 공식 추가 제출 여부는 별도 안내에 따른다.

## 5. 결과와 한계

전용 VM의 필수 기술 요구사항 11/11, main 병합 후 자동 시험 16/16을 확인했다. GitHub의 실제 journal 시험은 가상의 관제 출력과 실제 로그 전달 동작을 확인했다. 제공 앱은 기존 x86_64 Ubuntu VM 검증 범위이며 ARM64 실행·사용자 VM 직접 재현은 미확인이다. 선택 과제인 통계 보고서 및 시간 기반 보존 정책은 필수 구현 결과로 보고하지 않는다.

## 6. 최종 사용자 기재란

| 항목 | 직접 관측 내용 |
|---|---|
| 실습 환경·실행 버전·날짜/시간대 | NOT_VERIFIED |
| 필수 증거 8종의 사용자 재현 여부 | NOT_VERIFIED |
| 공식 19문항 설명·시연 | NOT_VERIFIED |
| 실제 학습자 기여 및 느낀 점 | 사용자 직접 작성 |
| 공식 평가 및 제출 상태 | NOT_VERIFIED |

기존 저장 기록을 학습자가 직접 실행한 결과로 표시하지 않는다. [직접 인수 체크리스트](../evaluation/final-handoff.md), [공식 평가 질문](../evaluation/criteria.md).
