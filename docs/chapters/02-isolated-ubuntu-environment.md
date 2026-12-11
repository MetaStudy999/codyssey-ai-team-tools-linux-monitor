# B4-1 제2장. 격리 Ubuntu 실습 환경 구축

> 교안 V1.0 · 공식 미션 기준과 안전한 환경 준비 권장안을 구분한다. 실제 게스트 설정 및 앱 시험은 미검증이다.

[제1장](./01-mission-and-operations.md) · [미션 원문](../mission.md) · [학습 목차](../../README.md#13-장별-따라하기) · [제2장 실습](../labs/02-isolated-ubuntu-environment.md) · [평가 원문](../evaluation/criteria.md)

## 학습 목표
- Ubuntu 버전, CPU 아키텍처 및 실행 환경을 확인한다.
- 가상머신과 컨테이너의 격리 범위를 설명하고 안전한 환경을 선택한다.
- 필수 도구와 제공 ZIP을 확인하고 복구 접속을 준비한다.

준비: 제1장 개념, 저장소, 격리 Linux 게스트와 일반 계정. 시스템 변경 전 승인 및 복구 가능 여부 확인.

## 2.1 Ubuntu 22.04 LTS 또는 동등 환경 및 CPU 아키텍처 확인

공식 환경은 Ubuntu 22.04 LTS(장기 지원, Long Term Support) 또는 동등한 Linux다. 기존 실습용 Linux를 우선 활용한다. 운영체제 버전과 CPU 아키텍처는 서로 다른 정보다.

| 항목 | 확인 방법 | 판단 |
|---|---|---|
| 배포판 | cat /etc/os-release | Ubuntu 22.04 또는 동등 환경 |
| 커널 | uname -r | 실행 중인 Linux 커널 |
| 아키텍처 | uname -m | x86_64 또는 aarch64 등 |
| 패키지 아키텍처 | dpkg --print-architecture (Ubuntu) | amd64 또는 arm64 |

제공 파일은 원문 기준 agent-app-linux-x86과 agent-app-linux-arm64다. 압축 내 실제 이름과 file 명령의 결과를 대조한 후 선택한다. macOS 호스트의 CPU만 보고 Linux 게스트의 실행 파일을 선택하지 않는다. 실행 파일이 다른 아키텍처용이면 Exec format error가 발생할 수 있다.

## 2.2 실습 VM/컨테이너와 운영 호스트 분리

가상머신(Virtual Machine, VM)은 독립 게스트 운영체제를 실행한다. 컨테이너(Container)는 일반적으로 호스트 커널을 공유하며 프로세스와 파일시스템을 격리한다. WSL2 및 OrbStack 등도 실제 게스트의 서비스 관리·네트워크 기능을 확인해야 한다.

| 기준 | 실습 VM | 일반 컨테이너 |
|---|---|---|
| SSH/방화벽/cron 검증 | 일반적인 Linux 서버 형태에 가까움 | systemd·네트워크 권한 제한 가능 |
| 자원 격리 | VM에 CPU/RAM 할당 | 런타임 자원 제한 필요 |
| 복구 | 스냅샷 및 콘솔 | 이미지 재생성/백업 볼륨 |
| 추천 | 전체 미션 실습 우선 후보 | 권한·서비스 검증이 가능한 경우 |

설계 목표: 실습용 Ubuntu VM 내부에서 SSH TCP 20022, 앱 TCP 15034, 역할별 계정, Bash 관제와 cron을 구성한다. 관리 PC와 운영 서버의 방화벽을 직접 수정하지 않는다. 외부 공개가 필요하지 않으므로 격리된 사설 네트워크를 우선한다. VM 콘솔을 통해 직접 로그인할 수 있는지 확인하고 네트워크 접속이 끊겨도 복구할 경로를 확보한다.

```mermaid
flowchart TD
 A[관리 PC] --> B[격리된 실습 네트워크]
 B --> C[Ubuntu 실습 VM]
 C --> D[SSH 앱 방화벽 cron]
 A --> E[VM 콘솔 복구 경로]
 E --> C
 F[운영 호스트] -. 변경 금지 .- C
```

## 2.3 GitHub·필수 명령·제공 ZIP 확인

| 도구 | 용도 | Ubuntu 패키지 예시 |
|---|---|---|
| git, unzip, file | 저장소·압축 목록·파일 형식 | git, unzip, file |
| sshd, ssh | 원격 접속 서버/클라이언트 | openssh-server, openssh-client |
| ss, ps, pgrep | 포트와 프로세스 | iproute2, procps |
| getfacl, setfacl | 접근 제어 목록(ACL) | acl |
| ufw 또는 firewall-cmd | 방화벽 | ufw 또는 firewalld 중 선택 |
| crontab | 주기 실행 | cron |
| logrotate | 선택 가능한 로그 회전 도구 | logrotate |

패키지 목록은 Ubuntu 실습 준비용이며 공식 원문이 특정 패키지 설치 방법을 강제하는 것은 아니다. Bash 자동화 구현 제약은 유지한다. 이미 설치되어 있는 것은 다시 설치할 필요가 없다. ZIP은 저장소의 assets/agent-app.zip에서 확인한다. 압축 CRC 시험은 파일 손상 검출이지 배포자 신원이나 실행 안전성 증명은 아니다.

## 2.4 변경 전 백업·복구 접속 확보

SSH 설정 변경 전 기존 구성과 리슨 상태, 방화벽 정책, 로그인 계정 및 현재 작업 커밋을 기록한다. VM 스냅샷 또는 운영 도구의 백업 기능을 사용하되 비밀 키는 저장소에 올리지 않는다. 설정 백업은 권한이 제한된 로컬 보관소에 둔다. 콘솔 로그인 가능 여부는 사람이 직접 확인한다.

다음 단계에서 SSH 설정을 바꾸기 전 sshd -t로 문법을 점검하고 새 접속이 성공하기 전 기존 관리 연결을 종료하지 않는 원칙을 적용한다. 방화벽을 먼저 무조건 활성화하거나 포트 전체를 열지 않는다. 이 장에서는 SSH 포트, 방화벽, 계정, cron 설정을 변경하지 않는다.

## 평가 연결

[B4-1-E01](../evaluation/EVALUATION_GUIDE.md#b4-1-e01) · [B4-1-E02](../evaluation/EVALUATION_GUIDE.md#b4-1-e02) · [B4-1-E04](../evaluation/EVALUATION_GUIDE.md#b4-1-e04) · [B4-1-E05](../evaluation/EVALUATION_GUIDE.md#b4-1-e05) · [B4-1-E07](../evaluation/EVALUATION_GUIDE.md#b4-1-e07) · [B4-1-E11](../evaluation/EVALUATION_GUIDE.md#b4-1-e11) · [B4-1-E13](../evaluation/EVALUATION_GUIDE.md#b4-1-e13) · [B4-1-E18](../evaluation/EVALUATION_GUIDE.md#b4-1-e18)

기초·준비 연결이며 원래 문항별 구현/검증 장은 유지한다. 필요한 근거: 실제 환경, 커밋, 도구 목록, ZIP 확인, 안전/복구 계획. [추적표](../evaluation/traceability.md). 답변은 DRAFTED이며 실행 근거는 NOT_VERIFIED이다.

## 이해 확인

### 문제 1. 왜 호스트와 실습 VM을 분리하는가?

<details><summary>정답 확인</summary>

SSH·방화벽·권한 변경이 운영 호스트에 영향을 주지 않도록 하기 위해서다.

</details>

### 문제 2. uname -m이 aarch64라면?

<details><summary>정답 확인</summary>

ARM64 파일을 후보로 선택하고 실제 파일 형식을 대조한다.

</details>

### 문제 3. ZIP 검사 성공은 실행 성공인가?

<details><summary>정답 확인</summary>

아니다. 압축 손상 확인에 불과하다.

</details>

### 문제 4. SSH 변경 전 필요한 복구 조건은?

<details><summary>정답 확인</summary>

콘솔 로그인·백업 및 기존 관리 연결을 확보한다.

</details>

## 다음 장

제3장. SSH 보안과 방화벽 구성. 실제 환경 점검 및 복구 조건을 확인한 후 진행한다.
