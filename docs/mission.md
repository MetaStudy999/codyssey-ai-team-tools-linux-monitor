# 미션 4-1. 컴퓨터가 알아서 자기 상태를 점검하게 만들기

> 미션 B4-1 — 리눅스 시스템 관제 및 자동화(Linux Monitor)
>
> 기준: 사용자가 제공한 미션 4-1 원문(2026-12-12). 요구사항, 수치, 경로, 제출물 및 예시를 유지하며 Markdown으로 정리했다. 평가항목은 별도 문서로 관리한다.

| 항목 | 내용 |
|---|---|
| 분야 | AI/SW 기초 |
| 구분 | Linux와 OS |
| 학습시간 | 40시간 |
| 필수/선택 | 필수 |
| 미션 제목 | 컴퓨터가 알아서 자기 상태를 점검하게 만들기 |
| 개발 환경 | Ubuntu 22.04 LTS 또는 동등 리눅스 환경 |

## 문제기술 — 기술적 설명

## 1. 미션 소개

서버 장애가 났을 때 로그가 없으면 원인 분석은 '감'에 의존하게 된다. 실제 현업에서는 복구 시간이 수 배로 늘어나고 같은 장애가 반복된다. 권한 관리, 네트워크 보안, 로그 자동화까지 서버를 운영하는 엔지니어처럼 직접 설계한다.

리눅스(Linux)는 현대 서버 개발 및 운영 환경의 표준 운영체제 중 하나이다. 단순히 명령어를 암기하는 1회성 학습이 아니라, 개발 커리어 내내 활용 가능한 안정적인 서버 운영 환경을 직접 구축해 보는 것이 핵심이다.

이 미션에서는 다중 사용자 환경에서의 권한 관리와 네트워크 보안 설정을 시작으로, 실제 서비스 배포 및 운영에 필수적인 시스템 리소스 관제와 로그 관리를 자동화하는 쉘 스크립트 개발을 수행한다.

최종적으로 단순한 리눅스 사용자를 넘어 애플리케이션 배포 환경을 구축하고, 시스템 상태를 관제하며 데이터로 기록할 수 있는 엔지니어링 역량을 갖춘다.

## 2. 최종 결과물

다음 두 가지 산출물을 제출해야 한다.

### 2.1 요구사항 수행 내역서 (문서 1개)

- 수행 내역
- 설정 및 명령어 기록: SSH 포트, 방화벽 규칙, 계정/그룹/ACL, 디렉토리/권한, 환경 변수, cron 등록 등
- 필수 증거 자료 체크리스트

| 번호 | 필수 증거 자료 | 확인 |
|---|---|---|
| 1 | SSH 포트 20022 변경 및 Root 원격 접속 차단 설정 확인 내역 | ☐ |
| 2 | 방화벽(UFW 또는 firewalld) 활성화 및 20022/tcp, 15034/tcp만 허용한 내역 | ☐ |
| 3 | 계정(agent-admin, agent-dev, agent-test)과 그룹(agent-common, agent-core) 생성 확인 내역 | ☐ |
| 4 | 디렉토리 구조 및 권한(ACL 포함) 확인 내역 | ☐ |
| 5 | 앱 Boot Sequence 5단계 [OK] 및 “Agent READY” 확인 내역 | ☐ |
| 6 | monitor.sh 실행 결과(프로세스/포트/리소스/경고) 내역 | ☐ |
| 7 | /var/log/agent-app/monitor.log 누적 기록 확인(최근 라인) 내역 | ☐ |
| 8 | crontab 매분 실행 등록 및 자동 실행 확인(1분 후 로그 증가) 내역 | ☐ |

### 2.2 자동화 스크립트 소스코드

- `monitor.sh`: 시스템 상태 수집 및 로깅 스크립트

## 3. 과제 목표

과제를 마친 후 학습자는 다음을 스스로 설명할 수 있어야 한다.

1. SSH 포트 변경과 Root 원격 접속 차단이 왜 기본 보안에 해당하는지 설명할 수 있다.
2. UFW 또는 firewalld 중 하나를 선택해 '필요 포트만 허용'하는 방화벽 정책을 구성하고 검증할 수 있다.
3. 역할 기반 계정/그룹과 접근 제어 목록(Access Control List, ACL)을 통해 공유 디렉토리와 보안 디렉토리를 분리하는 이유를 설명할 수 있다.
4. 환경 변수(AGENT_HOME 등)로 실행 환경을 고정하는 이유와 검증 방법을 설명할 수 있다.
5. 쉘 스크립트로 프로세스/포트/리소스 상태를 수집하고, 로그로 남겨 운영 문제를 추적하는 흐름을 설명할 수 있다.
6. crontab으로 모니터링을 주기 실행시키고, 로그 보존 정책(압축/삭제)이 왜 필요한지 설명할 수 있다.

## 4. 기능 요구사항 (필수)

다음 요구사항을 모두 만족해야 한다.

### 4.1 기본 보안 및 네트워크 설정

#### 4.1.1 SSH 설정

- SSH(Secure Shell, 원격 접속) 접속 포트를 **20022**로 변경한다.
- Root(최고 관리자) 원격 로그인을 차단한다.

확인 방법(예시):

- sshd 설정 파일에서 포트와 `PermitRootLogin` 확인
- `ss -tulnp` 실행 후 sshd 관련 리슨(LISTEN) 상태 확인

#### 4.1.2 방화벽 설정 (택 1)

- UFW 또는 firewalld 중 하나를 선택해 활성화한다.
- 인바운드(외부에서 서버로 들어오는 연결) 허용 포트는 TCP 20022와 TCP 15034만 허용한다.

| 프로토콜 | 포트 | 용도 |
|---|---:|---|
| TCP | 20022 | SSH |
| TCP | 15034 | APP |

확인 방법(예시):

- UFW: `ufw status`
- firewalld: `firewall-cmd --list-all`

### 4.2 계정/그룹/권한 체계 (협업 및 최소 권한)

#### 4.2.1 생성 계정

| 계정 | 역할 |
|---|---|
| agent-admin | 운영/관리, cron 실행자 |
| agent-dev | 개발/운영, monitor.sh 작성자 |
| agent-test | 품질 보증(QA)/테스트 |

#### 4.2.2 생성 그룹

| 그룹 | 구성원 |
|---|---|
| agent-common | agent-admin, agent-dev, agent-test |
| agent-core | agent-admin, agent-dev |

#### 4.2.3 디렉토리 구조 (AGENT_HOME 기준)

```text
$AGENT_HOME/
├── upload_files/
└── api_keys/

/var/log/agent-app/
```

#### 4.2.4 접근 권한 (핵심 정책)

| 디렉토리 | 그룹 | 접근 정책 |
|---|---|---|
| $AGENT_HOME/upload_files | agent-common | 그룹 읽기/쓰기(R/W) 가능 |
| $AGENT_HOME/api_keys | agent-core | 해당 그룹만 읽기/쓰기 가능 |
| /var/log/agent-app | agent-core | 해당 그룹만 읽기/쓰기 가능 |

확인 방법(예시):

- `id agent-admin`, `id agent-dev`, `id agent-test`
- `ls -l` 및 `getfacl`(ACL 사용 시)로 소유자, 그룹 및 권한 확인

### 4.3 애플리케이션 실행 환경 구성 (제공 Python 앱)

#### 4.3.1 환경 변수

| 환경 변수 | 값 또는 예시 |
|---|---|
| AGENT_HOME | 예: /home/agent-admin/agent-app |
| AGENT_PORT | 15034 |
| AGENT_UPLOAD_DIR | $AGENT_HOME/upload_files |
| AGENT_KEY_PATH | $AGENT_HOME/api_keys/t_secret.key |
| AGENT_LOG_DIR | /var/log/agent-app (미지정 시 기본값이므로 지정 권장) |

#### 4.3.2 키 파일 생성

- 경로: `$AGENT_HOME/api_keys/t_secret.key`
- 내용(실습용 문자열, 1줄): `agent_api_key_test`

#### 4.3.3 앱 실행 및 성공 기준

- 일반 계정으로 실행한다. Root 실행은 금지한다.
- 시작 점검(Boot Sequence) 5단계가 모두 [OK]로 출력되어야 한다.
- 마지막에 “Agent READY”가 출력되어야 한다.
- 앱이 `0.0.0.0:15034`에서 LISTEN 상태가 되어야 한다.
- 앱 종료는 Ctrl+C로 수행한다.

### 4.4 시스템 관제 자동화 스크립트 (monitor.sh) 구현

#### 4.4.1 파일 위치 및 권한 정책

| 항목 | 요구사항 |
|---|---|
| 경로 | $AGENT_HOME/bin/monitor.sh |
| 소유자 | agent-dev |
| 그룹 | agent-core |
| 권한 | 750 (rwxr-x---) |
| cron 실행 계정 | agent-admin (agent-core에 포함되어 실행 가능해야 함) |

#### 4.4.2 정상 동작 확인(Health Check) — 실패 시 종료

| 확인 항목 | 정상 조건 | 실패 처리 |
|---|---|---|
| 프로세스 | agent_app.py 또는 제공 앱 파일명이 실행 중 | exit 1 |
| 포트 | TCP 15034 LISTEN 상태 | exit 1 |

#### 4.4.3 상태 점검 — 경고만 출력

- UFW 또는 firewalld의 활성화 상태를 점검한다.
- 비활성 상태이면 `[WARNING]`을 출력하되 스크립트를 종료하지 않는다.

#### 4.4.4 자원 수집

- CPU(중앙처리장치) 사용률(%)
- MEM(메모리) 사용률(%)
- DISK_USED(루트 파티션 디스크) 사용률(%)

#### 4.4.5 임계값 경고 — 경고만 출력

| 항목 | 경고 조건 | 동작 |
|---|---|---|
| CPU | > 20% | [WARNING] 출력, 실행 계속 |
| MEM | > 10% | [WARNING] 출력, 실행 계속 |
| DISK_USED | > 80% | [WARNING] 출력, 실행 계속 |

임계값과 같은 경우가 아니라 초과(>)한 경우에 해당한다.

#### 4.4.6 로그 기록

- 로그 파일: `/var/log/agent-app/monitor.log`
- 로그 포맷:

```text
[YYYY-MM-DD HH:MM:SS] PID:... CPU:..% MEM:..% DISK_USED:..%
```

#### 4.4.7 로그 파일 용량 관리

- monitor.log가 커지면 최대 **10MB/10개 파일 유지**.
- 구현 방법은 자유: logrotate(로그 순환 관리 도구) 또는 스크립트 로직.

### 4.5 자동 실행(cron) 설정

- agent-admin 계정의 crontab에 monitor.sh를 매분 실행하도록 등록한다.
- 등록 후 1~2분 내 monitor.log에 새 라인이 자동 누적되는지 확인한다.

## 5. 보너스 과제 (선택)

### 5.1 보너스 1 — report.sh로 요약 리포트 자동 생성

- monitor.log를 분석해 CPU/MEM/DISK의 평균, 최대, 최소와 샘플 수를 콘솔에 출력한다.
- 추가 선택: 시작/종료 시간을 입력받아 해당 구간의 로그만 분석한다.

### 5.2 보너스 2 — 시간 기반 로그 보존 정책 (압축/아카이브/삭제)

| 정책 | 조건 및 대상 |
|---|---|
| 압축 | /var/log/agent-app/*.log 중 7일 이상 경과 파일 |
| 아카이브 이동 | /var/log/monitor/agent-app/archive/ |
| 삭제 | /var/log/monitor/agent-app/archive/*.gz 중 30일 이상 경과 파일 |

권장 예외 처리:

- 디렉토리 미존재
- 권한 부족
- 대상 파일 0개
- 위 상황에서는 안전하게 종료하거나 경고하도록 처리한다.

## 6. 개발 환경

- Ubuntu 22.04 LTS(장기 지원 버전) 또는 동등 리눅스 환경.
- 이전 미션에서 구성한 Linux 실습 환경(컨테이너/가상머신, VM)을 그대로 사용하는 것을 권장한다.

## 7. 제약 사항

### 7.1 구현 언어 및 도구

- 자동화 스크립트는 **Bash로만 작성**한다. Python 등으로 대체하는 것은 금지한다.
- 필요한 경우에만 sudo를 사용한다. 가능한 일반 계정으로 진행한다.

### 7.2 제공 애플리케이션

- 제공된 Python 앱은 실행 대상이다.
- 과제의 핵심은 관제/자동화 스크립트 구현이다.

## 8. 결과 예시 (Test Case)

아래 출력은 사용자 제공 원문의 참고 예시이며 정답 또는 실제 실행 결과가 아니다. 실제 문구와 구성은 달라도 된다.

### 8.1 앱 Boot Sequence 출력 예시

```text
> Starting Agent Boot Sequence...
[1/5] Checking User Account               [OK]
... Running as service user 'agent-admin' (uid=1001)
[2/5] Verifying Environment Variables     [OK]
... All required Envs correct
[3/5] Checking Required Files             [OK]
... Verified key file with correct key string.
[4/5] Checking Port Availability          [OK]
... Port 15034 is available.
[5/5] Verifying Log Permission            [OK]
... Log directory is writable: /var/log/agent-app
------------------------------------------------------------
All Boot Checks Passed!
Agent READY
```

### 8.2 monitor.sh 콘솔 출력 예시

```text
====== SYSTEM MONITOR RESULT ======

[HEALTH CHECK]
Checking process 'agent_app.py'... [OK] (PID: 48291)
Checking port 15034... [OK]

[RESOURCE MONITORING]
CPU Usage : 25.3%
MEM Usage : 5.2%
DISK Used  : 23%

[WARNING] CPU threshold exceeded (25.3% > 20%)

====== STATISTICS REPORT ======
[CPU]
Average : 21.4%
Maximum : 25.3% at 2026-02-25 14:00:05
Minimum : 10.2% at 2026-02-25 13:58:05
[Memory]
Average : 6.1%
Maximum : 9.8% at 2026-02-25 14:00:05
Minimum : 3.2% at 2026-02-25 13:58:05
[Samples]
Data Points: 10 samples

[INFO] Log appended: /var/log/agent-app/monitor.log
```

### 8.3 monitor.log 누적 예시

```text
[2026-02-25 13:58:01] PID:48291 CPU:10.2% MEM:3.2% DISK_USED:23%
[2026-02-25 13:59:01] PID:48291 CPU:18.7% MEM:5.0% DISK_USED:23%
[2026-02-25 14:00:01] PID:48291 CPU:25.3% MEM:9.8% DISK_USED:23%
```

### 8.4 report.sh 콘솔 출력 예시 (보너스 수행 시)

```text
====== STATISTICS REPORT ======
  [CPU]
    Average : 21.4%
    Maximum : 25.3% at 2026-02-25 14:00:05
    Minimum : 10.2% at 2026-02-25 13:58:05
  [Memory]
    Average : 6.1%
    Maximum : 9.8% at 2026-02-25 14:00:05
    Minimum : 3.2% at 2026-02-25 13:58:05
  [Samples]
    Data Points: 10 samples
```

> 참고: 원문의 monitor.sh 예시에는 통계 리포트가 포함되지만, 통계 요약 생성 자체는 5.1의 보너스 요구사항이다. 보너스의 DISK 통계도 요구되며, 원문 출력 예시에 생략되어 있다는 이유로 제외하지 않는다.

## 9. 데이터 및 제공 파일

| 항목 | 내용 |
|---|---|
| 데이터 파일 | [agent-app.zip](../backup/assets/agent-app.zip) |
| 단위문제 PDF 파일 | 사용자 제공 원문에 항목명만 있고 파일명/첨부는 확인되지 않음 |
| x86용 실행 파일 | agent-app-linux-x86 |
| ARM64용 실행 파일 | agent-app-linux-arm64 (ARM Apple 환경) |

CPU 아키텍처에 맞는 실행 파일을 선택한다. 제공 파일의 실제 압축 내용 및 동작 검증은 별도 실습에서 수행한다.

---

## 저장소 운영 참고 (미션 원문과 구분)

- [공통 AI 운영 지침 AGENTS.md](../AGENTS.md) V1.0.0
- [기존 확정 학습 목차 (14장)](../backup/README.md)
- [기존 자료 백업](../backup/)
- [진행 관리](progress.md)
- [미션 Notion 자료](https://app.notion.com/p/aimetalab/4-1-4339bf5712b6802ca76ee4030fbeaf03)
- [별도 평가항목 Notion 자료](https://app.notion.com/p/aimetalab/4-1-4339bf5712b680e7924fc7bcb7c445e0)

미션 분석 → 목차 → 장별 교안 → 장별 실습 → 통합 검증 → 평가 준비 → 슬라이드 → 발표 대본 → 전문가 질문 → 리허설 순서로 진행한다. 확정 목차와 평가 원문은 임의 변경하지 않는다.

이번 문서는 사용자가 제공한 미션 원문을 정리한 것이다. 실습 실행, 증거 수집, 평가 답변 작성 및 Notion 원문 대조는 완료한 것으로 간주하지 않는다.
