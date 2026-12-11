# B4-1 제1장. 미션 이해와 서버 운영 설계

> 교안 V1.0 · 현행 목차 기준 · 보충 기술 설명은 학습용이며 공식 원문을 변경하지 않는다. 실제 앱/시스템 시험은 미실시.

[미션 원문](../mission.md) · [학습 목차](../../README.md#13-장별-따라하기) · [제1장 실습](../labs/01-mission-and-operations.md) · [평가 원문](../evaluation/criteria.md)

**학습 목표**
- 필수 제출물 두 가지와 8개 증거를 구분한다.
- SSH·방화벽·권한·관제·로그의 역할을 자신의 말로 설명한다.
- 목표 구성과 장애 시 확인 순서를 그림으로 설명한다.

준비: 미션 원문, 평가 안내, 저장소 및 기본 터미널 개념. 별도 설치·관리자 권한은 이 장에서 요구하지 않는다.

## 1.1 미션 목표 및 필수 제출물

서버가 멈추거나 느려졌을 때 기록이 없다면 무엇이 고장 났는지 판단하기 어렵다. 이번 미션은 리눅스 서버에 보안과 권한을 설정하고, 앱 상태를 주기적으로 수집하는 Bash 프로그램을 만들어 운영 증거를 남기는 것이다. 공식 학습시간은 40시간이다.

### 제출물

| 구분 | 제출 내용 |
|---|---|
| 필수 1 | 요구사항 수행 내역서 1개: 설정·명령·실제 증거 |
| 필수 2 | monitor.sh 소스코드 |
| 선택 | report.sh 요약 통계, 7일 압축 및 30일 아카이브 삭제 |

수행 내역서에는 다음 증거를 수집한다.

1. SSH 20022 포트 및 Root 원격 로그인 차단.
2. UFW 또는 firewalld 활성화, TCP 20022/15034만 허용.
3. agent-admin/dev/test 계정 및 agent-common/core 그룹.
4. 디렉터리 접근 권한과 ACL.
5. 앱 부트 점검 5단계 [OK] 및 Agent READY.
6. monitor.sh 프로세스·포트·자원·경고 출력.
7. /var/log/agent-app/monitor.log의 누적 기록.
8. agent-admin crontab 매분 등록 및 1~2분 내 기록 증가.

이는 아직 확보한 증거가 아니라 수집 목표다. 공식 세부 조건은 [미션 원문](../mission.md)을 기준으로 한다.

## 1.2 장애 대응에서 로그·권한·보안의 역할

| 개념 | 쉬운 설명 | 실제 기술 역할 |
|---|---|---|
| SSH(Secure Shell) | 잠금장치가 있는 원격 출입문 | 원격 관리 연결; 포트 변경과 Root 직접 접속 차단 |
| 방화벽(Firewall) | 허용된 출입구만 열어 두는 경비원 | 인바운드 연결 정책 |
| 사용자·그룹·ACL | 역할마다 다른 열쇠 | 계정 및 접근 제어 목록(Access Control List)으로 권한 분리 |
| 정상 동작 확인(Health Check) | 기계가 켜져 있고 연결 가능한지 확인 | 대상 프로세스와 TCP 15034 LISTEN을 각각 확인 |
| 로그(Log) | 시간별 점검 일지 | 날짜·PID·CPU·MEM·DISK 기록 |
| cron | 정해진 시간에 울리는 알람 | agent-admin 계정의 매분 자동 실행 |

프로세스는 살아 있어도 포트가 열리지 않을 수 있다. 두 필수 정상 상태 중 하나가 실패하면 monitor.sh는 exit 1로 종료한다. 반면 방화벽 비활성 또는 자원 임계값 초과는 경고를 남기되 수집을 계속한다. CPU >20%, MEM >10%, 루트 디스크 >80%는 공식 경고 기준이며 같은 값은 초과가 아니다. 포트 변경만으로 인증 보안이 보장되는 것은 아니다.

역할별 설계: agent-common에는 세 계정 모두, agent-core에는 admin/dev만 포함한다. upload_files는 common 읽기·쓰기, api_keys와 /var/log/agent-app은 core만 읽기·쓰기 대상이다. 스크립트는 agent-dev 소유, agent-core 그룹, 750 권한을 목표로 한다. 실제 권한은 후속 장에서 검증한다.

## 1.3 목표 아키텍처와 전체 실습 순서

아래는 구현 전 목표 구성이다.

```mermaid
flowchart TD
 A[관리자 SSH 20022] --> B[방화벽 및 계정 권한]
 B --> C[일반 계정 Agent App TCP 15034]
 D[agent-admin cron 매분] --> E[monitor.sh]
 E --> F[프로세스와 포트 확인]
 F -->|정상| G[CPU MEM DISK 및 경고]
 F -->|실패| H[exit 1]
 G --> I[monitor.log 누적 및 회전]
```

실습 순서는 격리 환경 구축 → SSH/방화벽 → 계정/그룹 → 디렉터리 → 제공 앱 → Bash 관제 → 자원 측정 → 로그 관리 → cron → 선택 과제 → 통합 검증이다.

Bash만으로 자동화 스크립트를 작성해야 하며, 제공 앱은 실행 대상이다. 방화벽은 UFW 또는 firewalld 중 선택하고 두 도구를 동시에 설정할 필요는 없다. 로그 회전은 logrotate 또는 스크립트 방식으로 선택할 수 있다. 장점과 한계, 실제 선택 결과는 후속 실습에서 정한다.

### 짧은 사례

가상 상황: 앱 PID가 존재하지만 포트가 열리지 않는다. 프로세스만 확인하면 정상으로 오판한다. 이 경우 포트 확인 실패로 exit 1을 기대하고 앱 로그·설정·바인딩 상태를 조사한다. 이 사례는 실제 장애 기록이 아니다.

## 평가와 연결

[B4-1-E01](../evaluation/EVALUATION_GUIDE.md#b4-1-e01) · [B4-1-E02](../evaluation/EVALUATION_GUIDE.md#b4-1-e02) · [B4-1-E03](../evaluation/EVALUATION_GUIDE.md#b4-1-e03) · [B4-1-E04](../evaluation/EVALUATION_GUIDE.md#b4-1-e04) · [B4-1-E05](../evaluation/EVALUATION_GUIDE.md#b4-1-e05) · [B4-1-E06](../evaluation/EVALUATION_GUIDE.md#b4-1-e06) · [B4-1-E07](../evaluation/EVALUATION_GUIDE.md#b4-1-e07) · [B4-1-E08](../evaluation/EVALUATION_GUIDE.md#b4-1-e08) · [B4-1-E13](../evaluation/EVALUATION_GUIDE.md#b4-1-e13) · [B4-1-E14](../evaluation/EVALUATION_GUIDE.md#b4-1-e14) · [B4-1-E15](../evaluation/EVALUATION_GUIDE.md#b4-1-e15) · [B4-1-E16](../evaluation/EVALUATION_GUIDE.md#b4-1-e16)

위 ID는 본 장에서 기초 개념을 준비할 관련 평가 문항이며 기존 추적표의 실제 구현/검증 장은 유지한다. [공식 추적표](../evaluation/traceability.md)에서 나머지 시험 조건을 확인한다. 답변은 아직 DRAFTED이고 실제 증거는 NOT_VERIFIED이다.

## 이해 확인 및 핵심 요약

### 문제 1. 필수 제출물은?

<details><summary>정답 확인</summary>

수행 내역서 1개와 monitor.sh 소스.

</details>

### 문제 2. 프로세스와 포트를 왜 모두 확인하는가?

<details><summary>정답 확인</summary>

프로세스 존재가 리슨 상태를 보장하지 않기 때문이다.

</details>

### 문제 3. CPU가 정확히 20%라면?

<details><summary>정답 확인</summary>

공식 조건은 20% 초과이므로 CPU 경고 대상이 아니다.

</details>

### 문제 4. 왜 로그를 누적하는가?

<details><summary>정답 확인</summary>

시간별 비교 및 장애 발생 전후 원인 추적에 필요하다.

</details>

## 다음 장

제2장. 격리 Ubuntu 실습 환경 구축. 먼저 [실습](../labs/01-mission-and-operations.md)을 직접 실행하고 이해 확인 문제를 자신의 말로 답한다. 이 장의 완료는 본 미션의 구현 완료가 아니다.
