# B4-1 제3장 실습. SSH 보안과 방화벽 구성

> 문서 작성 완료 · 실제 사용자 환경 실행 NOT_VERIFIED. 예상과 실제를 구분한다.

[교안](../chapters/03-ssh-and-firewall.md) · [평가 안내](../evaluation/EVALUATION_GUIDE.md) · [추적표](../evaluation/traceability.md)

**목표:** SSH와 TCP 리슨 상태의 차이를 설명한다. SSH 20022 및 Root 원격 접속 차단을 안전하게 설정·검증한다. UFW 또는 firewalld 중 하나를 선택하고 인바운드 TCP 두 포트만 허용한다. 접속 실패의 원인을 구분하고 콘솔로 복구한다.

**준비:** 격리 Linux VM 및 제2장 복구 조건, 일반 계정. 예상 40~90분. 조건 미충족 시 설정·실행을 중단한다.

### 자동화 방법 (기존 수동 실습도 아래에 보존)

[초기 시스템 설정 스크립트](../../bin/mission-4-1-setup-system.sh)는 Ubuntu 22.04/24.04 LTS 전용 신규 가상 머신(VM)에서 SSH와 UFW를 단계적으로 설정한다. 운영 서버, WSL/컨테이너, 원격 SSH 및 일반 의사 터미널(pts)은 적용 대상이 아니다. 실제 변경 전에 VM의 문자 콘솔(예: /dev/tty3 또는 가상 직렬 콘솔)에서 관리자 로그인, 스냅샷 및 기존 계정의 SSH 로그인 수단을 확인한다. 초기 패키지 스크립트의 서비스 설치가 선행 조건이다.

**1. 현재 상태만 확인** (저장소 최상위, 변경 없음)

```bash
sudo bash bin/mission-4-1-setup-system.sh ssh --check
sudo bash bin/mission-4-1-setup-system.sh firewall --check
```

미설정 초기 VM의 종료 코드 1은 요구값 미충족이며 설치 실패를 뜻하지 않는다.

**2. SSH 자동 설정**

```bash
sudo bash bin/mission-4-1-setup-system.sh ssh --apply
```

확인 문구 `APPLY ssh`를 입력한다. 스크립트는 표준 SSH 설정 폴더, 문법, 기존 리슨 포트, UFW 상태를 검사하고 필요 시 표준 임시 런타임 디렉터리 `/run/sshd`를 준비한다. 기존 설정을 덮어쓰지 않고 `/etc/ssh/sshd_config.d/00-b41-lab.conf`에 Port 20022/PermitRootLogin no를 신규 생성한다. 원래 ssh.service 또는 Ubuntu 24.04 표준 ssh.socket 방식을 유지한다. 명시적 Port 22, 다른 Include/Match/ListenAddress, 사용자 정의 systemd 설정 또는 포트 충돌은 자동 해결하지 않고 중단한다. 이전 설정을 `/root/b41-ssh.*`에 백업한다. 새 설정 문법·유효 값·리스닝 검증이 실패하면 이번 파일만 제거하고 원래 SSH 방식을 복구 시도한다.

**3. 별도 클라이언트에서 새 SSH 접속 확인**

아래 USER와 VM_IP는 실제 기존 일반 관리 계정과 VM IP로 바꾼다. Root 거부는 유효 설정과 함께 확인한다. 새 포트에서 일반 계정 로그인이 성공하지 않으면 방화벽 적용을 진행하지 않는다.

```bash
ssh -p 20022 USER@VM_IP
ssh -o BatchMode=yes -p 20022 root@VM_IP
```

**4. 방화벽 자동 설정** (VM 콘솔)

```bash
sudo bash bin/mission-4-1-setup-system.sh firewall --apply
```

`APPLY firewall` 및 별도 클라이언트 접속 성공 확인 문구 `SSH_OK`를 입력한다. UFW가 비활성이고 기존 사용자 규칙이 비어 있거나 목표 포트만 있을 때만 적용한다. TCP 20022·15034 허용, 수신 기본 차단, 송신 기본 허용, UFW 활성화를 이 순서대로 진행한다. 이미 목표 상태이면 건너뛰며 활성인 비일치 UFW 또는 다른 규칙/방화벽 서비스는 자동 삭제·초기화하지 않는다. `/root/b41-ufw.*`에 구성과 기존 상태를 백업하고 실패 시 이전 비활성 상태와 설정을 복구 시도한다. UFW 사용자 규칙 검사는 사용자 정의 netfilter 규칙이나 외부 네트워크 정책까지 입증하지 않는다.

**5. 최종 확인**

```bash
sudo bash bin/mission-4-1-setup-system.sh ssh --check
sudo bash bin/mission-4-1-setup-system.sh firewall --check
```

별도 PC에서 SSH 재접속을 확인한다. 앱을 시작한 후 15034 연결 및 다른 리슨 포트의 차단을 검증한다. 자동 복구가 실패하면 VM 콘솔에서 백업 경로를 확인하고 승인된 스냅샷을 복원한다. 백업에는 SSH 호스트 키 등 비밀 데이터가 들어 있으므로 저장소에 올리지 않는다. 스크립트의 모의 시험은 통과했지만 사용자 VM의 실제 설정 및 외부 연결은 NOT_VERIFIED다.

참고: [Ubuntu UFW 설명서](https://manpages.ubuntu.com/manpages/noble/man8/ufw.8.html), [Ubuntu 24.04 SSH 소켓 설정 재로드 안내](https://lists.ubuntu.com/archives/foundations-bugs/2024-June/517043.html) (2026-12-17 확인). 아래 수동 절차의 ssh.service 단계는 소켓 방식에 그대로 적용하지 않는다.

## 실습 3.1 — 변경 전 기준선 확보

**필수 조건:** 제2장 완료, 본인 소유 전용 Ubuntu VM, 일반 계정의 관리 권한, VM 콘솔 로그인 확인, 스냅샷 확보. 아래 sudo -n은 암호 입력 없이 가능한 승인된 관리자 권한만 사용한다. 실패하면 중단한다. 원격 연결만 가능한 환경에서는 실행하지 않는다.

```bash
cat /etc/os-release
id
systemctl is-active ssh.service
systemctl is-active ssh.socket || true
sudo -n sshd -t
sudo -n sshd -T | grep -E '^(port|permitrootlogin|listenaddress) '
sudo -n ss -ltnp
sudo -n ufw status verbose
```

sshd 또는 ufw가 없다면 전용 VM에서 설치 승인을 받은 후 sudo -n apt-get install openssh-server ufw로 준비한다. 설치가 서비스를 시작할 수 있으므로 전용 VM에서만 한다. ssh.socket이 활성 상태이거나 기존 정책을 이해하지 못하면 다음 단계로 넘어가지 않는다.

## 실습 3.2 — SSH 설정 (조건 충족 시)

VM 콘솔에서 기존 설정 전체와 UFW 상태를 백업한다. 아래는 파일을 보호된 디렉터리에 보관하는 예시다. SSH 호스트 키 등 비밀이 포함될 수 있으므로 GitHub에 올리지 않는다.

```bash
backup=$(sudo -n mktemp -d /root/b4-1-ssh.XXXXXX)
sudo -n cp -a /etc/ssh "$backup/"
sudo -n cp -a /etc/ufw "$backup/"
printf 'Backup: %s\n' "$backup"
sudo -n grep -nE '^[[:space:]]*(Include|Port|PermitRootLogin|Match)' /etc/ssh/sshd_config
sudo -n ls -la /etc/ssh/sshd_config.d
```

cp -a는 권한과 속성을 보존한다. 기존 설정의 Include, Match, Port 중복을 직접 확인한다. 전용 VM에서 승인된 편집기로 다음 두 전역 지시문을 기존 설정과 충돌하지 않도록 반영한다. 예: sudo -n -e /etc/ssh/sshd_config (sudoedit 사용 가능 권한 필요). 전역 설정은 Match 블록 앞에 둔다.

```text
Port 20022
PermitRootLogin no
```

설정 파일 전체를 덮어쓰지 않는다. 다른 Port/PermitRootLogin 지시문과 Include 파일이 있으면 유효 설정을 대조하여 충돌을 해결한다.

```bash
sudo -n sshd -t &&
sudo -n sshd -T | grep -E '^(port|permitrootlogin) '
```

예상: port 20022, permitrootlogin no. 포트 22가 함께 나오거나 예상과 다르면 재시작 금지. UFW가 이미 활성 상태라면 20022/tcp 허용을 먼저 확인하고 필요한 승인된 허용 규칙을 추가한다.

```bash
sudo -n systemctl restart ssh.service
sudo -n systemctl is-active ssh.service
sudo -n ss -ltnp
```

별도 관리 PC 터미널에서 아래 명령의 USER와 VM_IP를 실제 일반 사용자 및 실습 VM 주소로 바꿔 실행한다.

```bash
ssh -p 20022 USER@VM_IP
ssh -o BatchMode=yes -p 20022 root@VM_IP
```

일반 사용자 접속 성공과 Root 거부를 확인한다. Root 접속 실패만으로 정책이 입증되지는 않으므로 유효 설정을 함께 기록한다. 기존 관리 연결을 종료하지 않는다.

## 실습 3.3 — UFW 정책 설정

기존 firewalld와 다른 방화벽 관리자가 활성 상태이면 중복 적용하지 않는다. 전용 VM에서 기존 허용 규칙이 없는지 먼저 확인한다. 기존 22 허용 등 불필요한 규칙은 20022 신규 접속 검증 후 번호를 확인하여 하나씩 제거한다. reset 또는 전체 초기화 금지.

```bash
sudo -n ufw status numbered
sudo -n ufw default deny incoming
sudo -n ufw default allow outgoing
sudo -n ufw allow 20022/tcp
sudo -n ufw allow 15034/tcp
sudo -n ufw --force enable
sudo -n ufw status verbose
sudo -n ufw status numbered
```

--force는 활성화 확인 질문을 생략하므로 콘솔·복구 조건을 확인한 전용 VM에서만 사용한다. 기존 규칙이 남으면 번호를 확인하고 불필요한 규칙만 승인 후 sudo -n ufw delete 번호로 삭제한다. 삭제 때마다 번호가 바뀔 수 있어 재조회한다. IPv6 사용 여부 및 규칙도 확인한다.

예상: active, 기본 deny incoming, TCP 20022/15034 허용만 존재. 독립 클라이언트에서 20022 접속을 다시 검증한다. 15034 앱이 아직 미실행이면 연결 실패는 정상일 수 있으며 방화벽 허용만 증명한다. 22 리슨 여부와 접근 정책을 따로 확인한다.

## 실습 3.4 — 진단 및 복구

```bash
sudo -n journalctl -u ssh.service -n 30 --no-pager
sudo -n ss -ltnp
sudo -n ufw status verbose
```

접속이 끊기면 콘솔에서 백업의 원래 설정을 확인하고 변경한 파일만 복원한다. sshd -t 성공 후 서비스를 복구하고 UFW는 변경 전 정책으로 복원한다. 전체 스냅샷 복원도 사전 승인된 방법일 때 사용한다. 기존 방화벽을 무조건 비활성화하지 않는다.

| 증거 | 실제 기록 |
|---|---|
| E01 유효 설정 + 리슨 + 일반 사용자/Root 시험 | 미실행 |
| E02 UFW 상태 + 허용/거부 정책 | 미실행 |
| E13 포트 변경의 보안 효과와 한계 | 사용자 설명 미확인 |
| E18 프로세스/포트 원인과 복구 순서 | 후속 앱 시험 포함 |

성공 기준은 실제 환경에서 두 필수 정책과 접속을 확인하는 것이다. 포트가 열리지 않는 조건은 본인 VM의 비실행 앱 또는 테스트 상태로 설명하고 운영 서비스 종료를 유발하지 않는다.

## 실습 완료 체크리스트

- [ ] 격리 및 복구 조건 확인
- [ ] 공식 설정과 실제 결과 대조
- [ ] 정상·실패 조건 및 로그 기록
- [ ] 관련 평가 질의를 사용자 직접 설명·재현

## 실제 수행 기록

| 항목 | 값 |
|---|---|
| 날짜·환경·Git 커밋 | 미기록 |
| 명령·실제 출력 | 미실행 |
| 예상 대비 및 실패/복구 | 미확인 |
| 사용자 직접 재현 | NOT_VERIFIED |

실제 증거 없이는 PASS로 표시하지 않는다.
