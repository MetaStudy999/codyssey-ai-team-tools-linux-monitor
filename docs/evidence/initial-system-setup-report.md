# B4-1 초기 시스템 설정 작업 보고서

실행 시각은 2026-12-17 07:04~07:06 KST이다. 시험 대상은 `main`의 `c295dbea9d8bb50b2f7abb868a7dae6388ce9f33`이다. Codex 한 개가 환경 확인, 요구사항 대조, 시험, 후속 계획을 순차 수행했다. [미션 원문](../mission.md) · [장별 학습 교안](../../README.md#13-장별-따라하기) · [평가 원문 19문항](../evaluation/criteria.md)

## 작업 시작 전 환경

| 항목 | 실행 명령 | 실제 관측값 |
|---|---|---|
| 운영체제와 CPU 아키텍처 | `cat /etc/os-release`, `uname -a`, `uname -m` | Ubuntu 24.04.5 LTS, x86_64, OrbStack 계열 커널 |
| 사용자와 권한 | `whoami`, `id`, `sudo -n -l` | 작업공간 소유 일반 계정. 현재 실행 셸에서 관리자 권한 상승 차단 |
| 가상화와 서비스 관리자 | `systemd-detect-virt`, `systemd-detect-virt --container`, `systemd-detect-virt --vm`, `ps -p 1 -o comm=` | 전체 및 컨테이너 조회는 `lxc`, 하위 VM 계층 조회는 `kvm`. 현재 셸의 PID 1은 `codex` |
| 콘솔과 원격 세션 표시 | `tty`, `SSH_CONNECTION`·`SSH_CLIENT`·`SSH_TTY` 존재 여부 조회 | `not a tty`, `SSH_CONNECTION`만 존재. 연결값은 기록에서 생략 |
| Git과 작업 위치 | `pwd`, `git --version`, `git status`, `git branch --show-current`, `git rev-parse HEAD` | 요청된 저장소 루트, Git 2.43.0, `main`, 작업 트리 깨끗함 |

현재 접속 환경은 컨테이너다. 승인된 전용 실습 가상 머신(Virtual Machine, VM)의 콘솔, 복구 스냅샷, 별도 접속 시험용 클라이언트는 확인할 수 없었다.

## 단계별 실제 결과

명령은 저장소 루트에서 실행했다. `PASS`는 표에 적힌 시험 기준을 충족했다는 뜻이다. `BLOCKED`는 환경이나 권한 제약, `NOT_VERIFIED`는 미실행 검증을 뜻한다.

| 단계 | 설정 전 상태와 실행 명령 | 설정 후 상태 및 판정 |
|---|---|---|
| 1. 실행 환경 | 위 표의 환경과 권한 조회 | **PASS** 환경 판별. VM용 설정 단계는 **BLOCKED** |
| 2. 저장소 준비 | `main`에 미반영 변경 없음. `git pull --ff-only` 실행 | **PASS** `Already up to date.` 재확인 결과 `HEAD`와 `origin/main` 모두 기준 커밋. 보고서 작성 전 작업 트리는 깨끗함 |
| 3. 초기 패키지 | `bash bin/mission-4-1-install-packages.sh --check`, `bash bin/mission-4-1-install-packages.sh --services --check`, `gh --version`, `nano --version` | **PASS** 현재 셸의 기본 15개, 서비스 포함 18개 설치 조회. 두 조회 모두 종료 0, GitHub 명령줄 도구(gh) 2.45.0, 편집기(nano) 7.2. 전용 VM 패키지 조회와 설치는 **BLOCKED** |
| 4. 원격 접속(SSH) | `sudo -n bash bin/mission-4-1-setup-system.sh all --check`는 sudo 단계에서 종료 1. 일반 권한으로 같은 스크립트를 호출한 읽기 전용 조회는 관리자 권한 검사에서 종료 2 | **BLOCKED** SSH 설정·서비스 변경 미실행. 실제 20022 리슨, 일반 계정 로그인과 최고 관리자(Root) 원격 로그인 차단은 **NOT_VERIFIED** |
| 5. 방화벽(UFW) | 승인된 VM과 별도 클라이언트의 SSH 로그인 확인 필요 | **BLOCKED** UFW 활성화와 규칙 변경 미실행. 실제 기본 정책과 TCP 20022·15034 연결 검증은 **NOT_VERIFIED** |
| 6. 사용자·그룹 | 승인된 VM 콘솔 및 관리자 권한 필요 | **BLOCKED** 계정·그룹 생성 미실행. 역할 그룹 구성과 보존 여부의 실제 VM 검증은 **NOT_VERIFIED** |
| 7. 통합 검증 | 아래의 문법 검사 및 지정 시험 3종 실행 | **PASS** 지정 시험 46건. 실제 VM `all --check` 완료는 **BLOCKED** |

### 시험 결과

| 시험 ID | 실행 명령 및 기대값 | 실제 출력 요약 |
|---|---|---|
| B41-INIT-SYNTAX | `bash -n bin/mission-4-1-install-packages.sh`, `bash -n bin/mission-4-1-setup-system.sh` 모두 종료 0 | **PASS** 두 파일 문법 정상 |
| B41-INIT-MOCK | `bash tests/system-setup-test.sh` 32건 통과 | **PASS 32/32**. SSH 서비스·소켓 처리 순서, 충돌 시 중단, UFW 규칙과 IP 버전, 복구 명령, 그룹 구성 등. 실제 시스템 설정 변경 없음 |
| B41-INIT-MONITOR | `bash tests/monitor-test.sh` 기존 시험 전체 통과 | **PASS 8/8**. 모의 입력으로 포트 소유자, 임계값, UFW 출력 판별. 임시 파일로 로그 누적·권한·10MB 경계·10개 보존·동시 기록·링크 거부 확인 |
| B41-INIT-DIAG | `bash tests/improvement-test.sh` 기존 시험 전체 통과 | **PASS 6/6**. 환경 변수 계약과 모의 출력·종료 코드 전달 확인 |

이전 전용 VM의 앱·방화벽·관제 시험은 당시 사용한 환경과 절차의 기록이다. 이번 초기 설정 스크립트의 VM 적용과 복구는 **NOT_VERIFIED**다. [기존 전용 VM 검증 기록](verification.md)

### 실패 원인, 변경 및 복구 상태

- 첫 Git 동기화 시 `.git/FETCH_HEAD`가 읽기 전용이어서 종료 1이었다. 권한 검토를 거친 동일한 `git pull --ff-only` 재실행은 성공했다.
- `sudo -n`은 현재 환경의 `no new privileges` 제한으로 Root 권한을 얻지 못했다. 이 종료 코드 1은 설정 스크립트가 발견한 요구값 미충족과 구별한다.
- 저장소 변경은 이 보고서와 진행 기록이다. 시스템 패키지, SSH, UFW, 사용자, 그룹, 환경 변수, 앱, cron의 변경 건수는 0이다. 새 시스템 백업 생성과 복구 실행 건수도 각각 0이다. 점검 종료 시점에 두 문서는 로컬에 작성되어 있었다.

## 전용 VM에서 이어서 검증할 순서

사용자는 승인된 Ubuntu 22.04/24.04 LTS 전용 VM의 가상 콘솔에 로그인하고, 복구용 스냅샷과 기존 일반 관리 계정을 확인한다. 표의 적용 명령은 VM의 저장소 루트에서 실행한다. 변경 전 상태, 실행 명령, 종료 코드, 변경 후 상태를 단계별로 기록한다. 백업 파일의 내용과 인증 값은 증빙에서 제외한다. [제2장 실습](../labs/02-isolated-ubuntu-environment.md)

| 순서 | 실행 및 사용자 확인 | 성공 기준 |
|---|---|---|
| 1. 패키지와 시작 상태 | `bash bin/mission-4-1-install-packages.sh --check`로 확인하고 필요한 경우 기본 스크립트 실행. 서비스 패키지가 필요하면 같은 스크립트를 `--services`로 실행하고 콘솔에서 `INSTALL` 입력. `--services --check`, `gh --version`, `nano --version`으로 확인. 이어서 `sudo bash bin/mission-4-1-setup-system.sh all --check`로 기준 상태 기록 | 패키지 조회 종료 0. 설정 스크립트에 도달하면 종료 1은 요구값 미충족 또는 영역별 점검 실패, 종료 2는 사전 조건·충돌 등의 중단을 뜻한다. 메시지와 함께 판단 |
| 2. SSH | `sudo bash bin/mission-4-1-setup-system.sh ssh --apply`, 직접 `APPLY ssh` 입력. `sudo sshd -t`, `sudo sshd -T \| grep -E '^(port\|permitrootlogin) '`, `sudo ss -ltnp`, 같은 스크립트의 `ssh --check` 확인. 별도 PC에서 `ssh -p 20022 USER@VM_IP` 실행. `USER`와 `VM_IP`는 기존 일반 관리 계정과 실습 VM 주소로 교체 | 문법 정상, `port 20022`, `permitrootlogin no`, 포트 20022 리슨 및 일반 계정 로그인 성공. 스크립트는 기존 SSH 서비스 방식과 Ubuntu 24.04의 소켓 방식을 확인 |
| 3. UFW | SSH 로그인 성공을 확인하고 콘솔에서 `sudo bash bin/mission-4-1-setup-system.sh firewall --apply` 실행. `APPLY firewall` 및 요청 시 `SSH_OK` 입력. `sudo ufw status verbose`, `sudo ufw status numbered`, `firewall --check` 확인 후 별도 PC에서 SSH 재접속 | UFW 활성, 수신 기본 차단·송신 기본 허용, 허용 TCP 20022·15034, SSH 재접속 성공. 실제 15034 외부 연결은 앱 리슨이 준비된 뒤 확인 |
| 4. 역할 계정 | `sudo bash bin/mission-4-1-setup-system.sh users --apply`, 직접 `APPLY users` 입력. `id agent-admin`, `id agent-dev`, `id agent-test`, `getent group agent-common`, `getent group agent-core`, `users --check`로 확인 | `agent-common`에는 세 계정. `agent-core`에는 `agent-admin`과 `agent-dev`. 기존 계정 인증과 권한 유지 |
| 5. 통합 검증 | `sudo bash bin/mission-4-1-setup-system.sh all --check`과 별도 PC 로그인 증빙 확인 | 종료 0과 SSH·UFW·그룹별 통과. 변경 전후 기록 및 스냅샷·백업의 위치 확인 |

SSH 또는 UFW 충돌이 나오면 콘솔에서 중단 지점과 현재 상태를 확인한다. 추가 규칙이 있거나 이미 활성화된 UFW가 목표와 다르면 스크립트가 중단한다. SSH·UFW 적용 중 실패하면 스크립트가 백업으로 복구를 시도하므로 콘솔에서 결과를 확인한다. 계정이 일부만 생성됐거나 자동 복구가 실패하면 그 상태를 기록하고 승인된 VM 스냅샷 복구 절차에 따른다. [제3장 SSH·UFW 실습](../labs/03-ssh-and-firewall.md) · [제4장 계정 실습](../labs/04-users-and-groups.md) · [Ubuntu OpenSSH 설정](https://ubuntu.com/server/docs/how-to/security/openssh-server/#configure-openssh) · [Ubuntu 방화벽 상태 확인](https://ubuntu.com/server/docs/how-to/security/firewalls/#check-the-status)

## 후속 자동화 계획

아래는 기존 실습과 소스의 읽기 전용 조사 결과다. 초기 VM 검증 결과를 보고하고 사용자가 승인한 뒤 적용한다. 각 작업은 적용 전 조회로 시작한다. 기존 상태가 목표와 일치하면 건너뛰고, 차이가 있으면 차이와 영향 범위를 기록한다. 새 항목은 단계별로 검증하며 실패하면 마지막으로 확인된 상태와 남은 변경을 기록한다.

| 순서와 작업 | 재사용할 자료와 계획 | 완료 기준 |
|---|---|---|
| 1. 디렉터리·소유권·접근 제어 목록(ACL) | 제5장 절차의 기존 경로·심볼릭 링크 확인, `install -d`, `setfacl`을 사용한다. `/srv/agent-app`과 `upload_files`는 `agent-common`, `api_keys`와 `/var/log/agent-app`는 `agent-core` 소유 그룹으로 둔다. 세 공유 하위 경로에는 그룹 권한을 상속할 기본 ACL을 둔다. [제5장 실습](../labs/05-directory-and-access-control.md) | `stat`과 `getfacl` 일치. 실제 계정별 임시 파일 시험에서 `agent-test`는 업로드에 쓰기 가능하고 키·로그에는 접근 거부 |
| 2. 환경 변수 | `AGENT_HOME`, `AGENT_PORT`, `AGENT_UPLOAD_DIR`, `AGENT_KEY_PATH`, `AGENT_LOG_DIR` 값을 기존 예시대로 맞추고 `bash bin/check-config.sh`로 검사한다. [환경 예시](../../config/mission.env.example) · [설정 검사](../../bin/check-config.sh) | 변수 간 경로와 포트가 계약에 맞고 키 파일이 승인된 권한으로 존재 |
| 3. 앱 설치와 시작 점검 | 제공 ZIP에 x86·ARM64 실행 파일이 있음을 `zipinfo -1`로 확인했다. VM 아키텍처에 맞는 파일을 고르고 기존 호환 실행기를 사용한다. 공식 `t_secret.key` 일반 파일과 상대 링크 `secret.key -> t_secret.key` 구성을 확인한다. [제6장 실습](../labs/06-agent-boot-check.md) · [호환 실행기](../../bin/start-agent.sh) · [기존 앱 실행 근거](verification.md#공식-키-파일을-사용한-앱-실행) | `agent-admin`으로 실행해 시작 점검(Boot Sequence) 5단계 `[OK]` 및 `Agent READY` 관측 |
| 4. TCP 15034 연결 | `sudo ss -4 -ltnp 'sport = :15034'`로 주소와 소켓 소유 프로세스 ID(PID)를 확인하고, 별도 클라이언트에서 연결을 확인한다. 미허용 포트 차단 시험은 기존 전용 VM 증거의 격리 절차에 따른다. [기존 연결 시험](verification.md#ufw-허용차단) | 앱 프로세스가 `0.0.0.0:15034`를 리슨하고 별도 클라이언트가 연결 성공 |
| 5. 관제 수동 실행 | 기존 `bin/monitor.sh`를 `agent-dev:agent-core`, 권한 `750`으로 설치하는 운영 절차를 재사용한다. `agent-admin`으로 수동 실행해 UFW 경고와 정상 표본을 확인한다. 현재 관제는 조회 권한이 없으면 UFW 상태를 `UNKNOWN`으로 보고한다. 권한이 추가로 필요한 경우 별도 승인 대상으로 기록한다. [관제 스크립트](../../bin/monitor.sh) · [통합 운영 안내](../operations.md) | 정상일 때 종료 0과 지정 형식 로그 한 줄 추가. 앱이나 해당 리슨이 없는 경우 종료 1과 성공 표본 미추가 |
| 6. 매분 실행 | 수동 실행 통과 후 `agent-admin`의 기존 일정표(crontab)를 백업하고, 저장소의 한 줄과 중복되는지 확인해 필요한 경우 한 번만 추가한다. [cron 예시](../../deploy/agent-admin.crontab) · [제10장 실습](../labs/10-cron-and-operational-verification.md#실습-104--전용-vm-실제-등록-및-복구-조건부) | 일정 한 건과 실제 cron 실행 기록. 1~2분 내 `monitor.log`에 새 표본 관측 |
| 7. 누적과 회전 | 기존 관제의 잠금과 크기 기반 회전 로직을 사용한다. 실제 운영 로그의 위치·권한·크기를 읽기 전용으로 확인하고 경계값은 임시 폴더 시험으로 재현한다. [제9장 실습](../labs/09-log-append-and-rotation.md) · [관제 시험](../../tests/monitor-test.sh) | 새 줄 추가 후 한도인 10,000,000바이트를 넘기려는 때 회전. 활성 파일과 `.1`~`.9`를 합쳐 최대 10개 유지. 경계·동시 기록 증빙 확보 |

현재 후속 계획은 작성 완료다. 새 VM에서의 디렉터리·앱·관제·cron 적용과 검증은 **NOT_VERIFIED**다.
