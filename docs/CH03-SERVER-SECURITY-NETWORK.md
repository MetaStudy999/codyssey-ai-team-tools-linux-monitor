# 제3장. 서버 보안 및 네트워크 설정

> 미션 B4-1 — Linux Monitor
>
> 대상: 리눅스, SSH, 방화벽을 처음 배우는 입문자
>
> 목표: 미션 전용 Ubuntu에서 SSH TCP 20022, Root 원격 로그인 차단, UFW 방화벽 TCP 20022·15034 허용을 구현하고 접속 및 복구 절차를 익힌다.

[전체 목차](../README.md) | [이전 장: 제2장 개발환경 구축](CH02-DEVELOPMENT-ENVIRONMENT.md)

## 시작하기 전에

**이 장은 실제 시스템 설정을 변경하는 실습입니다.** 제2장에서 준비한 별도 실습 머신 `codyssey-linux-lab`에서만 수행합니다. 학교 iMac의 기존 MCP, 터널, Codex 운영 머신 또는 다른 서버에는 적용하지 않습니다.

| 구분 | 미션 목표 |
|---|---|
| SSH 포트 | TCP 20022 |
| Root 원격 로그인 | 차단 (PermitRootLogin no) |
| 앱 통신 포트 | TCP 15034 |
| 방화벽 | UFW (원본은 firewalld도 허용) |
| 기본 인바운드 정책 | 새 외부 연결 기본 차단, 지정한 두 TCP 포트만 명시적으로 허용 |

UFW의 정상적인 루프백, 이미 연결된 통신, 필요한 ICMP 등의 기본 예외는 유지합니다. 두 포트만 허용한다는 요구사항은 일반적인 외부 신규 TCP/UDP 서비스 접근 규칙을 의미합니다.

### 실습 안전 수칙

- 기존 SSH 연결만으로 작업하지 마세요. macOS에서 OrbStack의 직접 콘솔을 열어 두고, 별도 창에서 SSH를 시험합니다.
- OrbStack 머신은 커널을 공유하고 자체 네트워크 및 포트 전달을 사용합니다. 독립 VM과 같은 격리라고 가정하면 안 됩니다. 학교 관리자의 허용 범위와 별도 실습 머신 여부를 먼저 확인하세요.
- 실습은 외부 인터넷에 공개되지 않는 승인된 사설 실습망에서 진행합니다. macOS 방화벽, 공유기 포트 전달, 운영 머신의 네트워크를 변경하지 않습니다.
- OrbStack에서 UFW에 필요한 기능이 지원되지 않거나 다른 머신에 대한 영향이 불명확하면 방화벽 변경을 중단하고 독립 Ubuntu VM을 이용하세요. UFW 상태 출력만으로 통과라고 판단하지 않습니다.
- 패키지 설치 및 관리자 명령은 `sudo -n`을 사용합니다. 권한이 없으면 중단하며 암호를 자동으로 입력하거나 우회하지 않습니다. SSH 키 생성 시 개인 키 보호용 암호를 직접 설정하는 것은 별개의 작업입니다.
- 명령 블록마다 실행 위치와 결과를 확인하세요. 예시 출력은 입력하지 않습니다. 오류가 발생하면 다음 변경 단계로 넘어가지 않습니다.
- 실제 앱은 제6장에서 설치하므로 이 장의 15034 포트는 방화벽 규칙만 먼저 설정합니다.

## 장별 세부 목차

- [3.1 SSH(원격 접속)의 개념과 원리](#31-ssh원격-접속의-개념과-원리)
- [3.2 SSH 서버 설치](#32-ssh-서버-설치)
- [3.3 SSH 포트 20022 변경](#33-ssh-포트-20022-변경)
- [3.4 Root 원격 로그인 차단](#34-root-원격-로그인-차단)
- [3.5 UFW(리눅스 방화벽) 설치](#35-ufw리눅스-방화벽-설치)
- [3.6 TCP 20022 포트 허용](#36-tcp-20022-포트-허용)
- [3.7 TCP 15034 포트 허용](#37-tcp-15034-포트-허용)
- [3.8 방화벽 활성화](#38-방화벽-활성화)
- [3.9 SSH 접속 및 방화벽 작동 확인](#39-ssh-접속-및-방화벽-작동-확인)
- [3.10 보안 설정 백업 및 복구](#310-보안-설정-백업-및-복구)

## 3.1 SSH(원격 접속)의 개념과 원리

SSH(Secure Shell, 보안 원격 셸)는 다른 컴퓨터의 터미널에 암호화된 통신으로 접속하는 기술입니다.

| 용어 | 쉽게 이해하기 |
|---|---|
| SSH 클라이언트 | 접속을 요청하는 프로그램(예: Mac의 ssh) |
| SSH 서버 | 접속을 받아 사용자 인증을 처리하는 프로그램(sshd) |
| IP 주소 | 네트워크에서 컴퓨터를 식별하는 주소 |
| TCP 포트 | 컴퓨터 내부에서 서비스로 연결하는 번호 |
| LISTEN | 서버가 연결을 기다리는 상태 |
| Root | Linux의 최고 관리자 계정(UID 0) |
| 공개키 / 개인키 | 공개키로 접속 자격을 등록하고 개인키로 본인임을 증명하는 인증 방식 |

```mermaid
flowchart LR
    MAC["macOS SSH 클라이언트"] -->|"암호화된 TCP 20022"| FW["Ubuntu UFW"]
    FW --> SSH["OpenSSH 서버"]
    SSH --> AUTH["일반 사용자 인증"]
    SSH -. "Root 로그인 거부" .-> ROOT["Root"]
    MAC -->|"TCP 15034: 제6장 앱"| FW
    FW --> APP["Agent App"]
```

기본 SSH 포트는 보통 22입니다. 미션은 20022로 변경합니다. 포트 변경은 일반적인 자동 스캔에 노출되는 빈도를 줄일 수 있지만, 인증이나 암호화를 대체하지 못합니다.

### 실습 1 — 작업 대상과 복구 콘솔 확인

**macOS 터미널 A:**

```bash
orb list
orb -m codyssey-linux-lab hostname
orb -m codyssey-linux-lab
```

- orb list: 머신 목록을 확인합니다.
- -m: 대상 머신을 명시합니다.
- hostname: 접속 대상 이름을 확인합니다.
- 마지막 명령은 SSH에 의존하지 않는 OrbStack 직접 콘솔에 접속합니다. 이 창을 복구용으로 계속 열어 두세요.

독립 VM을 사용한다면 VM 관리 프로그램에서 콘솔을 직접 열고 이 교재의 실습 머신 이름과 일치시키거나 담당자의 지시에 따라 별도 검증 절차를 준비하세요.

**Ubuntu 터미널 A:**

```bash
hostname
whoami
id -u
uname -s
cat /etc/os-release
ps -p 1 -o comm=
ip -br addr
```

- id -u: 현재 사용자의 숫자 ID를 출력합니다. 0이면 Root입니다.
- uname -s: 커널 이름을 확인합니다.
- ps -p 1 -o comm=: 초기 프로세스 이름을 확인합니다. 이 장은 systemd 기반 Ubuntu를 전제로 합니다.
- ip -br addr: 네트워크 인터페이스의 이름과 주소를 간략히 보여줍니다.

정상 조건: Linux, codyssey-linux-lab, 일반 사용자, Ubuntu, PID 1이 systemd. 다르면 중단합니다.

### 실습 2 — 공통 안전 검사 준비

Ubuntu 터미널 A에서 Bash를 사용합니다. 현재 셸이 Bash가 아니라면 먼저 `bash`를 실행합니다.

```bash
lab_guard() {
  [ "$(uname -s)" = Linux ] &&
  [ "$(hostname)" = codyssey-linux-lab ] &&
  [ "$(id -u)" != 0 ] &&
  [ "$(ps -p 1 -o comm=)" = systemd ] &&
  grep -qx 'ID=ubuntu' /etc/os-release &&
  sudo -n true || {
    echo "[STOP] 미션 전용 Ubuntu 및 관리자 권한을 확인하세요." >&2
    return 1
  }
}
lab_guard && echo "[OK] 작업 대상 확인"
```

| 문법 | 설명 |
|---|---|
| lab_guard() | 반복 사용할 안전 검사 함수 |
| [ ... ] | 조건이 참인지 확인 |
| && | 앞 명령이 성공할 때만 다음 명령 실행 |
| grep -qx | 전체 줄이 정확히 일치하는지 조용히 검사 |
| sudo -n true | 비대화형 관리자 권한 확인. 설정은 변경하지 않음 |
| >&2 | 오류 메시지를 표준 오류 출력으로 전달 |
| return 1 | 함수가 실패했다는 값을 반환 |

이 함수는 현재 터미널에만 존재합니다. 새 Ubuntu 터미널에서 변경 명령을 실행할 경우 다시 정의하세요. 이름 일치만으로 실제 격리가 보장되지는 않으므로 실습 환경을 직접 확인하는 것이 우선입니다.

## 3.2 SSH 서버 설치

### 실습 3 — SSH 설치 및 현재 상태 조회

Ubuntu 터미널 A에서 실행합니다. 먼저 기존 리슨 포트와 서비스 상태를 기록합니다.

```bash
ss -ltn
dpkg-query -W openssh-server 2>/dev/null
systemctl is-active ssh.socket ssh.service
```

- ss -ltn: TCP 연결 대기 포트를 숫자로 표시합니다.
- dpkg-query -W: 설치된 패키지와 버전을 조회합니다.
- 2>/dev/null: 이 설치 여부 조회에서 오류 출력만 숨깁니다.
- systemctl is-active: 서비스 활성 여부를 확인합니다. 설치 전에는 inactive 또는 unknown일 수 있습니다.

이미 설치된 OpenSSH 설정을 모르는 상태에서 덮어쓰지 않습니다. 다른 사용자가 이용하는 머신이라면 중단하세요.

```bash
lab_guard &&
sudo -n apt-get update &&
sudo -n env DEBIAN_FRONTEND=noninteractive apt-get install -y --no-remove openssh-server openssh-client
```

- apt-get update: 패키지 목록을 갱신합니다.
- apt-get install: 지정한 패키지를 설치합니다.
- openssh-server: 원격 접속을 받는 서버입니다.
- openssh-client: SSH 접속을 요청하는 클라이언트입니다.
- -y: 일반 설치 확인에 동의합니다.
- --no-remove: 기존 패키지 삭제가 필요하면 중단합니다.

설치 중 SSH 서비스가 자동 시작될 수 있으므로 사설 실습 환경에서만 진행합니다.

```bash
sudo -n /usr/sbin/sshd -t
systemctl status ssh.socket ssh.service --no-pager
sudo -n ss -ltnp
```

- sshd -t: 설정 문법과 서버 키 등 기본 구성을 검사합니다. 정상이라면 보통 출력이 없습니다.
- --no-pager: 화면을 넘기는 별도 프로그램 없이 출력합니다.
- ss의 -p: 가능하면 포트를 사용하는 프로세스 정보를 함께 표시합니다.

Ubuntu 24.04에서는 일반적으로 ssh.socket이 포트를 열고 연결이 오면 ssh.service를 실행합니다. ssh.service가 항상 active가 아니어도 socket이 정상이라면 이상이 아닐 수 있습니다.

### 실습 4 — 변경 전 SSH 설정과 서비스 상태 백업

아래 백업은 설치 후, 보안 정책 수정 전의 기준 상태를 보존합니다. 기존 운영 설정이나 개인키를 GitHub에 올리지 않습니다.

```bash
lab_guard && (
  set -e
  BACKUP=$(sudo -n mktemp -d /root/b4-1-security.XXXXXXXX)
  sudo -n cp -a /etc/ssh/sshd_config "$BACKUP/"
  sudo -n cp -a /etc/ssh/sshd_config.d "$BACKUP/"
  systemctl is-active ssh.socket ssh.service | sudo -n tee "$BACKUP/ssh-active-before.txt"
  sudo -n /usr/sbin/sshd -T | sudo -n tee "$BACKUP/sshd-effective-before.txt" >/dev/null
  printf 'SSH 백업 경로: %s\n' "$BACKUP"
)
```

- mktemp -d: 중복되지 않는 백업 폴더를 생성합니다.
- cp -a: 파일 권한과 속성을 가능한 한 유지하며 복사합니다.
- tee: 결과를 화면에 표시하면서 파일에도 저장합니다.
- sshd -T: 서버가 해석한 실제 설정을 출력합니다.
- set -e: 일반적인 명령 실패 시 이 블록을 중단합니다.

출력된 /root/b4-1-security.XXXXXXXX 형태의 실제 경로를 개인 실습 노트에 기록하세요. 백업은 Root 전용 영역에 두고 공유하거나 커밋하지 않습니다.

### 실습 5 — Mac에서 사용할 SSH 키 준비

개인키(Private Key)는 본인만 보관해야 하고, 공개키(Public Key)는 서버에 등록할 수 있습니다.

**macOS 터미널 B:**

```bash
mkdir -p "$HOME/.ssh"
chmod 700 "$HOME/.ssh"
ls -l "$HOME/.ssh/b4-1-lab-ed25519" "$HOME/.ssh/b4-1-lab-ed25519.pub"
```

파일이 없다는 결과는 처음이라면 정상입니다. 두 파일이 모두 없다면 아래 명령으로 실습 전용 키를 생성합니다. 이미 있다면 덮어쓰지 마세요.

```bash
ssh-keygen -t ed25519 -f "$HOME/.ssh/b4-1-lab-ed25519" -C "b4-1-lab"
```

- -t ed25519: 키 알고리즘 지정.
- -f: 저장 경로 지정.
- -C: 키의 설명 지정.
- 키 보호용 암호 입력 안내가 나오면 직접 설정합니다. 이 암호는 sudo 관리자 암호와 다릅니다.

```bash
cat "$HOME/.ssh/b4-1-lab-ed25519.pub"
```

출력되는 ssh-ed25519로 시작하는 공개키 한 줄을 복사합니다. .pub가 없는 개인키는 절대로 화면에 출력하거나 공유하지 않습니다.

**Ubuntu 터미널 A:** 현재 일반 사용자에게 Mac의 공개키를 등록합니다. 코드 블록 전체를 붙여넣으면 공개키를 입력하라는 안내가 나옵니다. 복사한 공개키 한 줄만 붙여넣고 Enter를 누릅니다.

```bash
lab_guard && (
  set -e
  umask 077
  mkdir -p "$HOME/.ssh"
  chmod 700 "$HOME/.ssh"
  printf 'Mac에서 복사한 ssh-ed25519 공개키 한 줄: '
  IFS= read -r LAB_PUB
  case "$LAB_PUB" in
    "ssh-ed25519 "*) ;;
    *) echo "중단: 공개키 형식을 확인하세요."; exit 1 ;;
  esac
  TMP_KEY=$(mktemp)
  trap 'rm -f -- "$TMP_KEY"' EXIT
  printf '%s\n' "$LAB_PUB" > "$TMP_KEY"
  ssh-keygen -lf "$TMP_KEY"
  touch "$HOME/.ssh/authorized_keys"
  chmod 600 "$HOME/.ssh/authorized_keys"
  if ! grep -Fxq -- "$LAB_PUB" "$HOME/.ssh/authorized_keys"; then
    printf '\n%s\n' "$LAB_PUB" >> "$HOME/.ssh/authorized_keys"
  fi
  echo "[OK] 공개키 등록 확인"
)
```

| 문법 | 의미 |
|---|---|
| umask 077 | 새 파일의 다른 사용자 접근을 제한 |
| IFS= read -r | 입력 한 줄을 그대로 읽기 |
| case / esac | 입력 형태 검사 |
| ssh-keygen -lf | 공개키의 형식과 지문 확인 |
| trap ... EXIT | 임시 파일만 블록 종료 시 정리 |
| chmod 700 / 600 | 사용자 본인만 디렉터리 또는 파일을 사용하도록 설정 |
| grep -Fxq | 공개키와 정확히 같은 한 줄이 있는지 확인 |
| >> | 기존 키를 지우지 않고 추가 |

기존 .ssh 폴더와 authorized_keys는 이 실습 전용 사용자의 것임을 먼저 확인하세요. 같은 키는 중복 등록하지 않습니다. 이 단계는 기존 키를 삭제하지 않습니다.

## 3.3 SSH 포트 20022 변경

### 실습 6 — 포트 충돌과 기존 설정 확인

Ubuntu 터미널 A:

```bash
sudo -n ss -ltnp
sudo -n /usr/sbin/sshd -T | grep -E '^(port|listenaddress|permitrootlogin) '
sudo -n grep -nEi '^[[:space:]]*(Include|Port|ListenAddress|Match|PermitRootLogin)[[:space:]]' /etc/ssh/sshd_config
sudo -n grep -RniE '^[[:space:]]*(Port|ListenAddress|Match|PermitRootLogin)[[:space:]]' /etc/ssh/sshd_config.d
systemctl cat ssh.socket
```

- grep -E: 여러 조건을 하나의 정규식으로 검색합니다.
- -n: 줄 번호 표시, -i: 대소문자 구분 없이 검색, -R: 하위 디렉터리 검색.
- systemctl cat: 서비스 기본 설정 및 추가 설정을 읽습니다.

확인 사항:

1. 20022 포트에 기존 서비스가 없을 것.
2. sshd_config에 sshd_config.d/*.conf를 읽는 Include 설정이 있을 것.
3. 별도의 활성 Port, 특정 ListenAddress, Match 조건, 사용자 지정 socket 포트가 있으면 자동 변경하지 말 것. Port 설정은 여러 개가 동시에 적용될 수 있고, 대부분의 다른 설정은 먼저 읽힌 값이 우선입니다.

기존 설정이 복잡하면 원인을 파악하거나 깨끗한 실습 VM으로 진행하세요. 기존 파일을 일괄 치환하지 않습니다.

### 실습 7 — 별도 SSH 설정 파일 작성

Ubuntu 터미널 A에서 실행합니다. 기본 설정 파일을 직접 수정하지 않고 미션 전용 파일을 생성합니다.

```bash
lab_guard && (
  set -e
  CONF=/etc/ssh/sshd_config.d/00-b4-1-port.conf
  if sudo -n test -e "$CONF" || sudo -n test -L "$CONF"; then
    echo "중단: 기존 설정 파일을 보존합니다."
    exit 1
  fi
  printf 'Port 20022\n' | sudo -n tee "$CONF" >/dev/null
  sudo -n chmod 644 "$CONF"
  sudo -n /usr/sbin/sshd -t
  sudo -n /usr/sbin/sshd -T | grep '^port '
)
```

- CONF: 변경 파일 경로 변수.
- test -e / -L: 기존 파일이나 링크가 있는지 확인.
- tee: 관리자 권한이 필요한 설정 파일에 기록.
- chmod 644: Root 소유의 설정 파일에 일반 사용자는 읽기만 가능하도록 함.
- sshd -t: 실제 서비스를 재시작하기 전에 오류 검사.

예상 결과:

```text
port 20022
```

22와 20022가 함께 출력되거나 다른 포트가 표시되면 다음 단계로 진행하지 않습니다. 3.10절의 복구 절차를 사용하고 기존 설정 충돌을 확인하세요.

### 실습 8 — SSH 변경 적용

Ubuntu 24.04에서는 systemd의 SSH 소켓 활성화(Socket Activation)로 인해 sshd_config 수정 후 서비스만 재시작해도 리슨 포트가 바뀌지 않을 수 있습니다. 설정을 다시 읽고 실제 포트가 바뀌었는지 확인해야 합니다.

Ubuntu 터미널 A(복구 콘솔 유지):

```bash
lab_guard && (
  set -e
  sudo -n /usr/sbin/sshd -t
  sudo -n systemctl daemon-reload
  if systemctl is-active --quiet ssh.socket; then
    sudo -n systemctl restart ssh.socket
    sudo -n systemctl try-restart ssh.service
  elif systemctl is-active --quiet ssh.service; then
    sudo -n systemctl restart ssh.service
  else
    echo "중단: 현재 SSH 실행 방식 확인 필요"
    exit 1
  fi
  sudo -n ss -ltnp
)
```

| 명령어 | 설명 |
|---|---|
| daemon-reload | systemd 설정과 생성된 소켓 설정을 다시 읽음 |
| is-active --quiet | 서비스가 활성인지 출력 없이 검사 |
| restart | 해당 서비스나 소켓을 재시작 |
| try-restart | 이미 실행 중인 서비스만 재시작 |

정상 조건: OpenSSH 또는 SSH 소켓이 TCP 20022에서 LISTEN하고, 기존 SSH 22 포트는 더 이상 열려 있지 않아야 합니다. `ss`에 보이는 22가 다른 서비스라면 그 원인을 먼저 확인합니다. 서비스가 둘 다 비활성 상태라면 상태·로그를 확인하고 임의로 실행 방식을 전환하지 않습니다.

```bash
sudo -n ss -ltnp '( sport = :20022 or sport = :22 )'
sudo -n journalctl -u ssh.socket -u ssh.service -n 20 --no-pager
```

journalctl은 서비스 로그를 읽고 -n 20은 최근 20줄을 표시합니다. 이 출력은 공개 저장소에 그대로 올리지 마세요.

## 3.4 Root 원격 로그인 차단

Root는 모든 시스템 파일을 수정할 수 있는 최고 관리자입니다. Root SSH 접속을 금지하면 일반 사용자로 먼저 인증하고 필요한 작업에만 관리자 권한을 사용할 수 있습니다.

### 실습 9 — Root 로그인 차단 파일 생성

Ubuntu 터미널 A:

```bash
lab_guard && (
  set -e
  CONF=/etc/ssh/sshd_config.d/00-b4-1-root.conf
  if sudo -n test -e "$CONF" || sudo -n test -L "$CONF"; then
    echo "중단: 기존 설정 파일을 보존합니다."
    exit 1
  fi
  printf 'PermitRootLogin no\n' | sudo -n tee "$CONF" >/dev/null
  sudo -n chmod 644 "$CONF"
  sudo -n /usr/sbin/sshd -t
  sudo -n /usr/sbin/sshd -T | grep '^permitrootlogin '
)
```

예상 결과:

```text
permitrootlogin no
```

PermitRootLogin no는 비밀번호뿐 아니라 공개키 인증을 이용한 Root SSH 로그인도 허용하지 않는 설정입니다. Root 계정 자체나 sudo 권한을 삭제하는 것은 아닙니다.

### 실습 10 — 적용 및 일반 사용자 접속 확인

```bash
lab_guard && (
  set -e
  sudo -n /usr/sbin/sshd -t
  if systemctl is-active --quiet ssh.socket; then
    sudo -n systemctl try-restart ssh.service
  elif systemctl is-active --quiet ssh.service; then
    sudo -n systemctl restart ssh.service
  else
    echo "중단: SSH 실행 상태 확인"
    exit 1
  fi
  sudo -n /usr/sbin/sshd -T | grep -E '^(port|permitrootlogin) '
  sudo -n ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub
  ip -4 -br addr
  whoami
)
```

위에서 표시된 서버 공개키 지문(Fingerprint), Ubuntu 일반 사용자 이름, 사설 IP를 기록합니다. 127.0.0.1은 해당 컴퓨터 자신을 뜻하므로 Mac에서 Ubuntu로 접속할 때 선택하지 않습니다. OrbStack에서 IP가 여러 개라면 공식 네트워크 안내 및 머신 정보에서 해당 머신의 직접 주소를 확인합니다.

**macOS 터미널 B:** 아래 블록은 사용자 이름과 IP를 직접 입력받습니다. 직접 확인한 사설 주소만 입력하세요.

```bash
printf 'Ubuntu 일반 사용자 이름: '
IFS= read -r LAB_USER
printf 'Ubuntu 실습 머신 사설 IPv4 주소: '
IFS= read -r LAB_IP
ssh -o IdentitiesOnly=yes -o ConnectTimeout=5 -o StrictHostKeyChecking=ask \
  -i "$HOME/.ssh/b4-1-lab-ed25519" -p 20022 "$LAB_USER@$LAB_IP"
```

| 옵션 | 설명 |
|---|---|
| -i | 사용할 실습용 개인키 지정 |
| -p 20022 | 접속할 SSH 포트 지정(소문자 p) |
| IdentitiesOnly=yes | 지정한 인증 키를 사용 |
| ConnectTimeout=5 | 연결을 시도하는 시간 제한 |
| StrictHostKeyChecking=ask | 처음 접속하는 서버의 키 확인 |

최초 접속 시 서버 지문을 물으면 Ubuntu 콘솔에서 확인한 서버 지문과 일치하는지 비교한 후 승인합니다. 다르면 중단합니다. 개인키 암호가 있으면 본인이 직접 입력합니다.

접속 후 `hostname`, `whoami`를 실행하여 올바른 머신과 일반 사용자임을 확인하고 `exit`으로 Mac으로 돌아옵니다. 복구 콘솔 A는 종료하지 않습니다. 일반 사용자 접속이 성공하지 않으면 UFW 활성화로 넘어가지 않습니다.

## 3.5 UFW(리눅스 방화벽) 설치

UFW(Uncomplicated Firewall)는 Ubuntu의 방화벽 관리 도구입니다. 들어오는 연결(Inbound)과 나가는 연결(Outbound)에 서로 다른 정책을 적용할 수 있습니다.

### 실습 11 — UFW 설치 및 기능 확인

Ubuntu 터미널 A:

```bash
lab_guard &&
sudo -n apt-get update &&
sudo -n env DEBIAN_FRONTEND=noninteractive apt-get install -y --no-remove ufw
```

```bash
sudo -n ufw version
sudo -n ufw status verbose
sudo -n ufw show added
sudo -n iptables -S
grep -E '^(IPV6|DEFAULT_INPUT_POLICY|DEFAULT_OUTPUT_POLICY|DEFAULT_FORWARD_POLICY)=' /etc/default/ufw
```

- ufw status verbose: 활성 상태와 기본 정책 확인.
- ufw show added: 비활성 상태에서도 등록된 UFW 사용자 규칙 조회.
- iptables -S: 현재 패킷 필터 규칙을 조회. 변경하는 명령이 아닙니다.
- grep: IPv6와 기본 정책 설정 조회.

**계속 진행 조건:** 신규 실습 머신의 UFW가 비활성이고 사용자 추가 규칙이 없으며, 방화벽 변경이 다른 환경에 영향을 주지 않는다는 점이 확인되어야 합니다. IPv6가 사용된다면 IPv6 정책도 적용되어야 합니다. iptables 조회가 권한 또는 커널 문제로 실패하면 중단합니다. UFW가 이미 활성화되어 있거나 기존 사용자 규칙 또는 다른 관리형 방화벽이 있으면 reset 또는 flush를 실행하지 않습니다.

OrbStack이 직접 전달하는 macOS localhost 연결은 일반적인 외부 인바운드 테스트와 경로가 다를 수 있습니다. 사설 실습망의 별도 클라이언트에서 실제 패킷 필터링을 확인할 수 없으면 독립 VM을 사용합니다.

### 실습 12 — UFW 변경 전 백업

```bash
lab_guard && (
  set -e
  FW_BACKUP=$(sudo -n mktemp -d /root/b4-1-ufw.XXXXXXXX)
  sudo -n cp -a /etc/ufw "$FW_BACKUP/"
  sudo -n cp -a /etc/default/ufw "$FW_BACKUP/default-ufw"
  sudo -n ufw status verbose | sudo -n tee "$FW_BACKUP/status-before.txt"
  sudo -n ufw show added | sudo -n tee "$FW_BACKUP/rules-before.txt"
  printf 'UFW 백업 경로: %s\n' "$FW_BACKUP"
)
```

백업 경로를 기록하세요. 이 교재의 간단 복구 절차는 기존에 UFW가 비활성이고 추가 사용자 규칙이 없는 깨끗한 실습 머신을 전제로 합니다.

## 3.6 TCP 20022 포트 허용

### 실습 13 — SSH 허용 규칙 등록

Ubuntu 터미널 A:

```bash
lab_guard &&
sudo -n ufw allow 20022/tcp &&
sudo -n ufw show added
```

- allow: 해당 통신을 허용하는 규칙 추가.
- 20022/tcp: TCP 프로토콜의 20022 포트만 지정.
- show added: 등록된 규칙을 확인.

이 시점에서 UFW가 비활성이라면 규칙은 등록되었지만 실제 차단 정책은 아직 활성화되지 않은 상태입니다. 22/tcp 또는 OpenSSH 프로필을 추가하지 않습니다. 이 프로필이 22번을 허용할 수 있기 때문입니다.

실제 외부 운영 서버에서는 관리자 출발지 IP 제한이 더 적절할 수 있습니다. 이번 명령은 승인된 사설 실습망에서 원본 미션 요구 포트를 구현하는 예시입니다. 인터넷에 공개하는 설정은 수행하지 않습니다.

## 3.7 TCP 15034 포트 허용

### 실습 14 — 앱 허용 규칙 등록

Ubuntu 터미널 A:

```bash
lab_guard &&
sudo -n ufw allow 15034/tcp &&
sudo -n ufw show added
```

예상 결과(형식은 버전에 따라 다를 수 있습니다):

```text
ufw allow 20022/tcp
ufw allow 15034/tcp
```

방화벽 규칙을 만들었다고 앱이 실행되는 것은 아닙니다. 15034가 LISTEN 상태가 되는 것은 제6장 앱 실행 이후입니다.

다른 포트 허용 규칙이 있으면 이 시점에서 중단하고 원인을 확인합니다. 알 수 없는 기존 규칙을 자동으로 삭제하지 않습니다.

## 3.8 방화벽 활성화

### 실습 15 — 기본 정책과 적용 전 확인

Ubuntu 터미널 A:

```bash
lab_guard &&
sudo -n ufw default deny incoming &&
sudo -n ufw default allow outgoing &&
sudo -n ufw show added
```

- default deny incoming: 별도 허용되지 않은 신규 인바운드 연결을 기본 거부.
- default allow outgoing: 일반적인 아웃바운드 연결을 기본 허용.
- 기존 UFW 기본 예외 및 라우팅 정책은 임의로 제거하지 않습니다.

활성화 전 Mac 터미널 B에서 20022 SSH 접속이 성공하는지 한 번 더 확인합니다.

```bash
ssh -o IdentitiesOnly=yes -o ConnectTimeout=5 -i "$HOME/.ssh/b4-1-lab-ed25519" -p 20022 "$LAB_USER@$LAB_IP" hostname
```

위 변수는 3.4절에서 입력한 값입니다. 새 Mac 터미널을 열었다면 사용자와 IP를 다시 입력하세요. 원격 hostname 출력이 codyssey-linux-lab인지 확인합니다.

### 실습 16 — 임시 테스트 서버로 차단 전 연결 확인

이 단계는 UFW가 실제로 외부 연결을 차단하는지 3.9절에서 비교하기 위한 것입니다. 사설망에서만 수행합니다. Python은 여기서 임시 연결 시험용이며 필수 관제 스크립트는 Bash로 구현합니다.

Ubuntu의 **별도 직접 콘솔 C**에서 (복구 콘솔 A는 유지) 실행합니다.

```bash
hostname
ss -ltn '( sport = :18080 )'
```

호스트 이름이 codyssey-linux-lab이고 18080이 사용 중이지 않을 때만 실행합니다.

```bash
(
  [ "$(uname -s)" = Linux ] && [ "$(hostname)" = codyssey-linux-lab ] || exit 1
  TEST_DIR=$(mktemp -d) || exit 1
  printf 'B4-1 firewall test\n' > "$TEST_DIR/index.html"
  printf '실습 머신의 사설 IPv4 주소: '
  IFS= read -r BIND_IP
  [ -n "$BIND_IP" ] || exit 1
  python3 -m http.server 18080 --bind "$BIND_IP" --directory "$TEST_DIR"
)
```

- mktemp -d: 임시 폴더 생성.
- python3 -m http.server: 간단한 시험용 HTTP 서버 실행.
- --bind: 지정한 사설 IP에서만 연결 대기.
- --directory: 임시 테스트 파일만 제공하도록 지정.

실제 서비스 디렉터리나 홈 폴더를 노출하지 않습니다. 이 서버는 테스트가 끝나면 콘솔 C에서 Ctrl+C로 종료합니다.

Mac 또는 승인된 별도 사설망 클라이언트에서 연결을 확인합니다. Mac 터미널 B:

```bash
curl --noproxy '*' --connect-timeout 3 --max-time 5 "http://$LAB_IP:18080/"
```

- --noproxy '*': 프록시를 사용하지 않고 직접 연결.
- --connect-timeout 3: 연결 시간 제한 3초.
- --max-time 5: 전체 요청 시간 제한 5초.

예상 결과: B4-1 firewall test.

활성화 전부터 연결이 되지 않으면 테스트 경로가 올바른지 확인하고, 비교 검증 없이 차단 성공으로 판단하지 않습니다.

### 실습 17 — UFW 활성화

아래를 실행하기 전에 20022 SSH 연결 정상, 18080 시험 연결 정상, 백업 확보, 직접 복구 콘솔 정상, 실습망 격리 확인을 마칩니다.

Ubuntu 터미널 A:

```bash
lab_guard &&
sudo -n ufw --force enable &&
sudo -n ufw status verbose &&
sudo -n ufw status numbered
```

- --force enable: SSH 연결 중단 가능성에 관한 확인 질문을 생략하고 방화벽을 활성화합니다. 위 안전 조건을 직접 확인한 후에만 사용합니다.
- status numbered: 규칙에 번호를 붙여 출력합니다.

예상 결과(예시):

```text
Status: active
Default: deny (incoming), allow (outgoing), disabled (routed)

To                         Action      From
--                         ------      ----
20022/tcp                  ALLOW IN    Anywhere
15034/tcp                  ALLOW IN    Anywhere
20022/tcp (v6)             ALLOW IN    Anywhere (v6)
15034/tcp (v6)             ALLOW IN    Anywhere (v6)
```

IPv6 규칙 표시는 설정에 따라 달라집니다. 실제 네트워크가 IPv6를 지원한다면 IPv6 차단도 별도로 확인해야 합니다. Anywhere는 승인된 실습 네트워크 내 모든 출발지에 대한 규칙이지, 인터넷 공개를 권장하는 뜻이 아닙니다.

오류가 발생하면 기존 운영 머신에서 재시도하지 말고 3.10절 복구 방법을 확인합니다.

## 3.9 SSH 접속 및 방화벽 작동 확인

### 실습 18 — 서버 설정과 실제 리슨 포트 조회

Ubuntu 터미널 A:

```bash
sudo -n /usr/sbin/sshd -t
sudo -n /usr/sbin/sshd -T | grep -E '^(port|permitrootlogin) '
sudo -n ss -ltnp '( sport = :22 or sport = :20022 or sport = :15034 or sport = :18080 )'
sudo -n ufw status verbose
sudo -n ufw status numbered
```

정상 목표:

| 확인 내용 | 예상 상태 |
|---|---|
| SSH 설정 문법 | 오류 없음 |
| port | 20022 |
| permitrootlogin | no |
| TCP 22 | SSH LISTEN 없음 |
| TCP 20022 | LISTEN |
| TCP 15034 | 아직 앱 미설치라면 LISTEN 없음도 정상 |
| TCP 18080 | 시험용 서버가 실행되는 동안 LISTEN |
| UFW | active, 지정 포트 허용 규칙만 존재 |

### 실습 19 — 외부 연결 허용·차단 비교

Mac 터미널 B(또는 실제 인바운드 필터를 통과하는 별도 사설망 클라이언트):

```bash
ssh -o IdentitiesOnly=yes -o ConnectTimeout=5 -i "$HOME/.ssh/b4-1-lab-ed25519" -p 20022 "$LAB_USER@$LAB_IP" hostname
curl --noproxy '*' --connect-timeout 3 --max-time 5 "http://$LAB_IP:18080/"
```

- SSH 20022: 올바른 머신의 hostname이 출력되어야 합니다.
- TCP 18080: 활성화 이전 연결 성공, 활성화 이후 연결 실패가 관찰되어야 합니다. 서버 C는 여전히 LISTEN 상태여야 합니다.

OrbStack 연결 경로 특성상 18080 연결이 계속 성공한다면 방화벽 차단이 검증된 것이 아닙니다. 기존 방화벽 정책을 약화시키거나 운영 머신의 규칙을 변경하지 않고, 독립 Ubuntu VM의 사설망으로 전환하여 같은 비교 시험을 수행하세요.

Root 접속 차단은 sshd -T 결과와 실제 설정을 확인합니다. 설정에 Match 조건이 있다면 해당 연결 조건에서의 설정도 검토해야 합니다. Root 계정에 테스트 비밀키를 설치하거나 Root 비밀번호를 새로 지정할 필요는 없습니다. 단순 인증 실패만으로 Root 차단 정책을 독립적으로 증명할 수는 없습니다.

15034 실제 앱 연결 확인은 제6장에서 수행합니다. 지금은 규칙만 검증하며 앱이 없다는 이유로 임의의 대체 앱을 상시 실행하지 않습니다.

**테스트 종료:** 콘솔 C에서 Ctrl+C를 누르고, 터미널 A에서 `ss -ltn '( sport = :18080 )'`으로 시험 서버가 종료되었는지 확인합니다.

### 자주 발생하는 오류

| 오류 | 확인 사항 및 해결 |
|---|---|
| Connection refused | 서버 또는 포트 LISTEN 여부 확인. ssh.socket과 ssh.service 로그 조회 |
| Connection timed out | IP, 네트워크 경로, 방화벽 및 VM 격리 확인 |
| Permission denied (publickey) | 사용자 이름, 공개키 등록, .ssh 권한, 개인키 선택 확인 |
| REMOTE HOST IDENTIFICATION HAS CHANGED | 예상치 못한 서버 변경 가능성. 복구 콘솔에서 서버 지문 확인 후에만 기존 항목 처리 |
| Port 22가 계속 열림 | sshd -T, 기존 Port/ListenAddress, systemd 소켓 설정 충돌 확인 |
| ufw status 오류 | 커널 방화벽 기능·권한 확인. 독립 VM 대안 사용 |
| 18080 차단 시험 실패 | 직접 IP 경로와 서버 LISTEN 상태 확인. OrbStack 전달 경로를 실제 방화벽 통과로 가정하지 않음 |
| 15034 연결 실패 | 제6장 앱 실행 전이면 정상일 수 있음 |

## 3.10 보안 설정 백업 및 복구

### 실습 20 — 정상 설정 보존

Ubuntu 터미널 A:

```bash
lab_guard && (
  set -e
  FINAL_BACKUP=$(sudo -n mktemp -d /root/b4-1-security-final.XXXXXXXX)
  sudo -n cp -a /etc/ssh/sshd_config "$FINAL_BACKUP/"
  sudo -n cp -a /etc/ssh/sshd_config.d "$FINAL_BACKUP/"
  sudo -n cp -a /etc/ufw "$FINAL_BACKUP/"
  sudo -n cp -a /etc/default/ufw "$FINAL_BACKUP/default-ufw"
  sudo -n ufw status verbose | sudo -n tee "$FINAL_BACKUP/ufw-status.txt"
  sudo -n /usr/sbin/sshd -T | sudo -n tee "$FINAL_BACKUP/sshd-effective.txt" >/dev/null
  printf '최종 설정 백업: %s\n' "$FINAL_BACKUP"
)
```

백업은 관리자 전용 영역에서 보존합니다. 실제 키, 서버 주소, 사용자 정보가 포함된 기록은 공개 GitHub에 올리지 않습니다. 백업 폴더 생성은 상태 복구와 동일한 것이 아니므로 변경 전 백업과 변경 후 백업을 구분하세요.

### 실습 21 — 장애 발생 시 복구 (정상 동작 중에는 실행하지 않음)

복구는 macOS에서 `orb -m codyssey-linux-lab`으로 열린 직접 콘솔 또는 독립 VM 콘솔에서 진행합니다. 기존 운영 머신에는 절대 실행하지 않습니다.

#### A. UFW 때문에 접속할 수 없는 경우

먼저 방화벽 활성화 직후 SSH 연결이 실패한 경우에 한해 방화벽을 일시적으로 비활성화합니다. 사설망 안에서만 복구하고 필요하면 외부 네트워크 연결을 분리하세요.

```bash
lab_guard &&
sudo -n ufw disable &&
sudo -n ufw status verbose
```

disable은 차단 정책을 비활성화하는 명령입니다. 등록된 규칙을 모두 삭제하는 reset과는 다릅니다. 비활성화 상태로 운영 완료 처리하지 않습니다. 20022가 허용되는지, 올바른 대상인지 확인한 후 3.8절로 돌아갑니다.

변경 전 상태로 돌아가는 것이 목적이고, 변경 전 UFW가 비활성·추가 규칙 없음이 확인된 경우에만 추가했던 두 규칙을 개별 제거합니다.

```bash
lab_guard &&
sudo -n ufw delete allow 20022/tcp &&
sudo -n ufw delete allow 15034/tcp &&
sudo -n ufw show added
```

이 명령은 지정된 허용 규칙만 제거합니다. 기본 정책은 기록해 둔 변경 전 /etc/default/ufw 값과 비교해 필요한 경우 관리자 승인 아래 복원합니다. 예를 들어 기존 INPUT DROP, OUTPUT ACCEPT라면 위에서 설정한 기본 정책과 동일합니다. 기존 정책이 달랐다면 기록을 기준으로 복구해야 합니다. 다른 규칙이 발견되거나 복구 결과가 다르면 추가 삭제·reset을 하지 않고 담당자와 함께 백업을 복원합니다.

#### B. SSH 포트 변경 또는 설정 문법 오류가 발생한 경우

이 절차는 이 장에서 직접 만든 두 설정 파일만 비활성화합니다. 원래 파일은 건드리지 않습니다. 복구 실행 전에 해당 파일의 내용이 이번 실습에서 만든 것인지 확인하세요.

```bash
sudo -n cat /etc/ssh/sshd_config.d/00-b4-1-port.conf
sudo -n cat /etc/ssh/sshd_config.d/00-b4-1-root.conf
```

아래는 **변경 전 상태 복원용**입니다. Root 차단 정책이 이전 상태로 돌아갈 수 있으므로 사설 실습망에서만 실행합니다.

```bash
lab_guard && (
  set -e
  RECOVERY=$(sudo -n mktemp -d /root/b4-1-ssh-recovery.XXXXXXXX)
  for name in 00-b4-1-port.conf 00-b4-1-root.conf; do
    CONF="/etc/ssh/sshd_config.d/$name"
    if sudo -n test -f "$CONF"; then
      sudo -n mv -- "$CONF" "$RECOVERY/"
    fi
  done
  sudo -n /usr/sbin/sshd -t
  sudo -n systemctl daemon-reload
  if systemctl is-active --quiet ssh.socket; then
    sudo -n systemctl restart ssh.socket
    sudo -n systemctl try-restart ssh.service
  elif systemctl is-active --quiet ssh.service; then
    sudo -n systemctl restart ssh.service
  else
    echo "중단: 변경 전 서비스 실행 방식 기록을 확인하세요."
    exit 1
  fi
  sudo -n /usr/sbin/sshd -T | grep -E '^(port|permitrootlogin) '
  sudo -n ss -ltnp
  printf '비활성화한 설정 보관 위치: %s\n' "$RECOVERY"
)
```

- for / done: 지정 파일 두 개를 순서대로 처리합니다.
- mv: 파일을 삭제하지 않고 Root 전용 복구 폴더로 이동합니다.
- --: 이후 문자열을 명령 옵션으로 해석하지 않게 합니다.

변경 전 백업과 실제 상태가 일치하는지 확인합니다. 이전 SSH 포트가 22라면 20022 접속이 더 이상 되지 않을 수 있습니다. UFW가 활성화된 채 이전 SSH 포트로 돌아가면 해당 포트가 차단될 수 있으므로 직접 콘솔에서 정책을 복구한 후 접속을 시험합니다.

둘 다 비활성화되어 있거나 원래 설정까지 변경되었다면 변경 전 백업 기록을 바탕으로 담당자와 함께 복원합니다. 전체 /etc를 덮어쓰거나 운영 머신을 재부팅하는 방식은 사용하지 않습니다.

### 제3장 마무리

정상적인 실습 완료 상태는 SSH TCP 20022 연결 대기 및 일반 사용자 접속 성공, Root 원격 로그인 차단, UFW 활성 및 지정 포트 허용, 미허용 TCP 연결 차단 확인입니다. 실제 15034 앱의 실행은 제6장에서 확인합니다.

이 문서는 따라하기 교재이며 별도의 평가항목 목차를 추가하지 않습니다. 실제 환경의 결과가 예상과 다르면 해당 단계에서 중단하고 원인을 확인합니다.

다음 장은 제4장 사용자 및 그룹 관리입니다. agent-admin, agent-dev, agent-test와 agent-common, agent-core를 생성하고 역할에 따라 권한을 구분합니다.

### 참고 문서

- [Ubuntu Server — OpenSSH server](https://ubuntu.com/server/docs/how-to/security/openssh/)
- [Ubuntu Server — Firewall](https://ubuntu.com/server/docs/firewalls/)
- [Ubuntu SSH 소켓 활성화 및 24.04 변경 사항](https://discourse.ubuntu.com/t/sshd-now-uses-socket-based-activation-ubuntu-22-10-and-later/30189)
- [Ubuntu 24.04 SSH 포트 갱신 안내](https://lists.ubuntu.com/archives/foundations-bugs/2024-June/517043.html)
- [OrbStack Architecture](https://docs.orbstack.dev/architecture)
- [OrbStack Linux machines](https://docs.orbstack.dev/machines/)

[전체 따라하기 목차로 돌아가기](../README.md)
