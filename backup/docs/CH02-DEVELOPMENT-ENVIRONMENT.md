# 제2장. 개발환경 구축

> 미션 B4-1 — Linux Monitor (리눅스 시스템 관제 및 자동화)
>
> 대상: macOS 및 Ubuntu를 처음 사용하는 입문자
>
> 목표: 기존 운영 환경을 건드리지 않고 별도 Ubuntu 실습 머신과 개발 도구, Git 저장소, 제공 앱 파일을 준비한다.

[전체 목차](../README.md) | [이전 장: 제1장 미션 이해](CH01-MISSION-INTRO.md)

## 시작하기 전에

이 장에서 만드는 것은 미션 전용 Linux 개발환경입니다. 기존 MCP(모델 컨텍스트 프로토콜) 서버, OpenAI 터널, Codex 실행기가 운영 중인 Ubuntu를 재설치하거나 변경하지 않습니다.

원본 미션은 Ubuntu 22.04 LTS 또는 동등한 리눅스 환경을 허용합니다. 이 교재는 Ubuntu 24.04 LTS를 사용합니다. LTS(Long Term Support)는 장기 지원 버전이라는 뜻입니다.

| 구분 | 환경 |
|---|---|
| 호스트(Host, 실제 컴퓨터) | iMac · macOS |
| 리눅스 실행 도구 | OrbStack |
| 기존 운영 머신 | 기존 이름 그대로 유지(예: codyssey-ai-team) |
| 신규 실습 머신 | codyssey-linux-lab |
| 신규 운영체제 | Ubuntu 24.04 LTS(Noble) |
| 권장 자원 한도 | CPU 2코어, 메모리 4GB, 디스크 20GB |
| 개발 저장소 | MetaStudy999/codyssey-ai-team-tools-linux-monitor |
| 앱 원본 파일 | 교육기관에서 제공한 agent-app.zip |

**명령어 복사 방법:** 각 코드 블록의 복사 버튼으로 명령만 복사하고, 지정된 터미널에 붙여넣은 뒤 Enter를 누르세요. 예시 출력은 복사하지 않습니다. macOS 터미널에서는 Command+V, 다른 터미널에서는 프로그램의 붙여넣기 기능을 사용하세요. 각 블록은 순서대로 실행합니다.

**중요한 안전 기준**

- macOS 터미널용과 Ubuntu 터미널용 명령을 구분합니다.
- 기존 운영 머신을 삭제·재시작·복제하거나 OrbStack 전체를 초기화하지 않습니다.
- 관리자 명령은 신규 실습 머신에 한해 실행합니다. 자동 설치에는 `sudo -n`을 사용합니다. 암호가 필요한 경우 자동으로 실패하도록 하고, 임의로 권한을 우회하지 않습니다.
- 이 장에서는 SSH 포트, 방화벽 정책, 새 사용자, Cron 예약을 설정하지 않습니다. 해당 실습은 제3장 이후 수행합니다.
- OrbStack Linux 머신은 공유 호스트 자원과 통합 네트워크를 사용합니다. 독립 커널을 쓰는 완전한 VM(가상 머신)과 동일한 보안 격리가 아닙니다. 후속 장에서 방화벽이나 포트 제한을 실제로 구현할 수 없는 경우 독립 VM으로 전환해야 합니다. 기존 운영 머신의 방화벽을 대신 변경하면 안 됩니다.
- 명령이 실패하면 오류를 확인하고 성공한 단계까지만 유지합니다.

## 장별 세부 목차

- [2.1 iMac 시스템 환경 확인](#21-imac-시스템-환경-확인)
- [2.2 OrbStack 설치 및 환경 확인](#22-orbstack-설치-및-환경-확인)
- [2.3 미션 전용 Ubuntu 생성](#23-미션-전용-ubuntu-생성)
- [2.4 Ubuntu 기본 환경 설정](#24-ubuntu-기본-환경-설정)
- [2.5 필수 패키지 설치](#25-필수-패키지-설치)
- [2.6 GitHub 저장소 연결](#26-github-저장소-연결)
- [2.7 제공 애플리케이션 파일 준비](#27-제공-애플리케이션-파일-준비)
- [2.8 개발환경 정상 작동 확인](#28-개발환경-정상-작동-확인)

## 2.1 iMac 시스템 환경 확인

### 개념 이해

iMac의 실제 운영체제는 macOS입니다. OrbStack은 이 macOS 위에서 Linux 머신을 실행하는 도구입니다.

CPU 아키텍처(Architecture, 명령어를 처리하는 하드웨어 구조)는 제공 앱의 종류를 선택할 때 중요합니다. Intel Mac은 일반적으로 x86_64, Apple Silicon Mac은 arm64 계열입니다.

### 실습 1 — macOS 버전과 하드웨어 확인

**실행 위치: macOS 터미널.** Finder에서 응용 프로그램 → 유틸리티 → 터미널을 실행하세요.

```bash
sw_vers
uname -m
sysctl -n hw.logicalcpu
sysctl -n hw.memsize
df -h "$HOME"
```

| 명령어 | 의미 |
|---|---|
| `sw_vers` | macOS 이름과 제품 버전, 빌드 번호를 확인합니다. |
| `uname -m` | 현재 명령 실행 환경의 CPU 아키텍처를 표시합니다. |
| `sysctl -n hw.logicalcpu` | 논리 CPU 개수를 숫자로만 출력합니다. |
| `sysctl -n hw.memsize` | 전체 메모리 크기를 바이트 단위로 표시합니다. |
| `df -h "$HOME"` | 홈 폴더가 있는 파일시스템의 저장공간 및 남은 용량을 확인합니다. |

메모리를 GiB(기비바이트)로 쉽게 읽으려면 다음 명령을 실행합니다.

```bash
sysctl -n hw.memsize | awk '{printf "RAM: %.1f GiB\n", $1 / 1024 / 1024 / 1024}'
```

- `|`는 앞 명령의 결과를 다음 명령에 전달하는 파이프입니다.
- `awk`는 입력받은 데이터를 계산하거나 출력하는 도구입니다.
- `$1`은 입력 첫 번째 값을 뜻하고, 1024로 세 번 나누면 바이트를 GiB로 환산합니다.
- `%.1f`는 소수점 아래 한 자리까지 표시합니다.

예상 출력 예시: RAM: 32.0 GiB. 실제 숫자는 다를 수 있습니다.

OrbStack 공식 문서는 macOS 14 이상을 요구합니다. 이미 정상 작동 중인 OrbStack이라면 이 미션 때문에 업그레이드할 필요는 없습니다. 새로 설치할 경우 학교 장비의 설치 정책과 공식 지원 조건을 먼저 확인하세요.

## 2.2 OrbStack 설치 및 환경 확인

### 실습 2 — 기존 설치 여부 확인

**실행 위치: macOS 터미널**

```bash
command -v orb
```

- `command -v`는 실행 명령을 찾습니다.
- 경로가 나오면 OrbStack 명령줄 도구가 등록되어 있다는 뜻입니다.
- 아무것도 나오지 않으면 OrbStack이 없거나 CLI(명령줄 인터페이스)가 아직 등록되지 않았을 수 있습니다.

이미 설치되어 있다면 아래를 실행합니다.

```bash
orb version
orb list
```

- `orb version`: OrbStack 버전을 확인합니다.
- `orb list`: 생성되어 있는 Linux 머신의 목록을 확인합니다.

기존 운영 머신의 이름을 기록하고, 신규 머신 이름과 구분합니다. 목록에 codyssey-linux-lab이 이미 있으면 생성하지 말고 2.3절의 기존 머신 확인 절차를 진행합니다.

### 설치되어 있지 않은 경우에만

1. [OrbStack 공식 다운로드](https://orbstack.dev/download)에서 macOS용 앱을 받습니다.
2. 다운로드 파일을 열고 안내에 따라 응용 프로그램 폴더에 설치합니다.
3. OrbStack 앱을 실행하고 필요한 초기 설정을 진행합니다.
4. 학교 장비에서 관리자 승인이 필요한 경우 담당자에게 요청하세요. 설치 제한을 우회하지 않습니다.
5. 터미널을 새로 열어 `orb version`, `orb list`를 다시 확인합니다.

Homebrew가 이미 설치되어 있고 해당 장비에 앱 설치가 허용된 경우에만 다음 설치 방법을 대신 사용할 수 있습니다.

```bash
brew install --cask orbstack
```

- brew는 macOS용 패키지 관리자입니다.
- install은 설치, --cask는 GUI 앱 설치 방식을 의미합니다.
- 기존 OrbStack이 정상이라면 이 명령도 실행하지 않습니다.

설치 확인 후에도 orb 명령이 보이지 않으면 OrbStack 앱의 CLI 설정과 터미널 재실행 여부를 확인합니다. 기존 서비스를 멈추거나 앱을 강제로 재설치하지 않습니다.

## 2.3 미션 전용 Ubuntu 생성

### 개념 이해

Linux 머신은 별도의 파일시스템과 사용자 환경을 제공합니다. 동일한 macOS 위에 여러 Linux 머신을 두면 실습 파일과 운영 파일을 구분할 수 있습니다.

```mermaid
flowchart TD
    MAC["iMac / macOS"] --> ORB["OrbStack"]
    ORB --> OLD["기존 운영 Ubuntu: MCP / 터널 / Codex"]
    ORB --> LAB["신규 codyssey-linux-lab: Ubuntu 24.04"]
    LAB --> B41["B4-1 시스템 관제"]
    LAB --> B42["후속 B4-2 장애 진단"]
```

이 구성은 운영 환경 변경을 방지하기 위한 권장 방식입니다. 머신 이름이나 자원 한도는 미션 자체의 필수 조건이 아닙니다.

### 실습 3 — 머신 생성

**실행 위치: macOS 터미널**

먼저 반드시 목록을 확인합니다.

```bash
orb list
orb create --help
```

`orb create --help`는 현재 설치 버전에서 지원하는 옵션을 보여줍니다.

codyssey-linux-lab이 목록에 **없을 때만** 다음 명령을 실행합니다.

```bash
orb create --memory 4G --cpus 2 --disk 20G ubuntu:noble codyssey-linux-lab
```

| 옵션 | 설명 |
|---|---|
| `orb create` | 새 Linux 머신을 만듭니다. |
| `--memory 4G` | 머신에 허용되는 메모리 상한을 4G로 지정합니다. |
| `--cpus 2` | CPU 사용 한도를 2코어로 지정합니다. |
| `--disk 20G` | 디스크 용량 한도를 20G로 지정합니다. |
| `ubuntu:noble` | Ubuntu 24.04 LTS 배포판을 선택합니다. noble은 코드 이름입니다. |
| `codyssey-linux-lab` | 신규 머신 이름입니다. |

자원 제한 옵션은 OrbStack 공식 문서 기준입니다. 실제 설치 버전에서 지원하지 않으면 옵션을 억지로 실행하지 말고 앱의 머신 생성 화면에서 Ubuntu 24.04와 이름을 선택한 뒤 머신별 자원 설정을 확인합니다. 자원 한도는 예약된 전용 자원이나 현재 사용량을 의미하지 않습니다.

이미 codyssey-linux-lab이 있으면 새로 만들거나 삭제하지 말고 그 머신이 이 실습에 사용하도록 준비된 것인지 확인하세요. 용도를 확인할 수 없으면 다른 머신을 선택하거나 기존 작업을 보존한 채 중단합니다.

### 실습 4 — 신규 머신 접속

```bash
orb list
orb -m codyssey-linux-lab uname -s
orb -m codyssey-linux-lab
```

- `-m codyssey-linux-lab`: 접속할 머신을 명시합니다. 머신 이름을 생략하면 기본 머신으로 접속할 수 있으므로 사용하지 않습니다.
- `uname -s`: 지정 머신의 커널 이름을 확인합니다. Linux가 정상입니다.
- 마지막 명령은 지정 머신의 대화형 셸(명령을 계속 입력할 수 있는 환경)에 접속합니다.

이제부터 Ubuntu 터미널입니다. macOS로 돌아가려면 `exit`을 입력합니다. exit은 해당 셸을 종료할 뿐 머신 자체나 MCP 서버를 중지하지 않습니다.

## 2.4 Ubuntu 기본 환경 설정

### 실습 5 — 작업 대상 식별

**실행 위치: 신규 Ubuntu 터미널**

```bash
hostname
whoami
uname -s
uname -m
cat /etc/os-release
pwd
ps -p 1 -o comm=
```

| 명령어 | 설명 |
|---|---|
| `hostname` | 현재 Linux 머신의 호스트 이름을 확인합니다. |
| `whoami` | 로그인 사용자 이름을 확인합니다. |
| `uname -s` | Linux인지 확인합니다. |
| `uname -m` | Linux 머신이 사용하는 CPU 아키텍처를 확인합니다. |
| `cat /etc/os-release` | Ubuntu 버전 정보를 확인합니다. |
| `pwd` | 현재 디렉터리를 확인합니다. |
| `ps -p 1 -o comm=` | PID 1인 초기 프로세스의 이름만 출력합니다. systemd 사용 여부를 판단하는 데 도움이 됩니다. |

예상 결과: hostname은 codyssey-linux-lab, uname은 Linux, Ubuntu 버전은 24.04, 초기 프로세스는 보통 systemd입니다. 실제 사용자 이름은 다를 수 있습니다.

호스트 이름이 다르면 자동 설치 명령을 진행하지 않습니다. OrbStack에서 머신 선택을 확인하세요. 호스트 이름을 억지로 변경하지 않습니다.

### 실습 6 — 개발 폴더 생성

다음 블록은 머신 이름 및 운영체제가 일치할 때만 홈 디렉터리 아래에 실습 폴더를 생성합니다.

```bash
(
  set -e
  [ "$(uname -s)" = Linux ] && [ "$(hostname)" = codyssey-linux-lab ] || {
    echo "중단: 미션 전용 Ubuntu인지 확인하세요."
    exit 1
  }
  mkdir -p "$HOME/workspaces" "$HOME/mission-inputs/b4-1"
  ls -ld "$HOME/workspaces" "$HOME/mission-inputs/b4-1"
)
```

- `( ... )`: 별도의 셸 환경 안에서 블록을 실행합니다.
- `set -e`: 일반적인 명령 실패 시 이 블록을 중단합니다. 현재 대화형 셸을 닫지 않습니다.
- `[ ... ]`: 조건이 참인지 확인합니다.
- `&&`: 앞 조건이 성공해야 다음 조건을 확인합니다.
- `||`: 앞 조건이 실패할 때 오른쪽 중단 처리를 실행합니다.
- `$(명령)`: 명령의 출력값을 가져옵니다.
- `mkdir -p`: 필요한 폴더와 상위 폴더를 만들며, 이미 존재하는 폴더를 지우지 않습니다.
- `$HOME`: 로그인 사용자의 홈 디렉터리입니다.
- `ls -ld`: 두 폴더의 소유자와 권한을 확인합니다.

폴더 용도는 다음과 같습니다.

```text
~/workspaces/
  └── codyssey-ai-team-tools-linux-monitor/  # 제2.6절에서 복제

~/mission-inputs/b4-1/                      # 제2.7절에서 원본 앱 보관
  └── agent-app.zip
```

앱 원본과 Git 저장소를 분리합니다. 공개 레포에 교육기관 제공 파일이나 비밀 키가 실수로 올라가는 것을 예방할 수 있습니다.

### 실습 7 — 관리자 권한 확인

```bash
if sudo -n true; then
  echo "관리자 권한: 비대화형 실행 가능"
else
  echo "중단: 관리자 권한 또는 학교 장비 정책 확인 필요"
fi
```

- `sudo`는 허용된 관리자 권한으로 명령을 실행합니다.
- `-n`은 비대화형(non-interactive) 옵션입니다. 암호가 필요한 경우 묻지 않고 실패합니다.
- `true`는 아무 변경도 하지 않고 성공 코드 0을 반환합니다.

OrbStack은 기본 사용자에게 암호 없는 sudo를 제공하는 것이 일반적이지만, 실제 권한은 환경별로 다를 수 있습니다. 실패하면 패키지 설치를 진행하지 말고 담당자에게 확인합니다.

## 2.5 필수 패키지 설치

### 어떤 도구가 필요한가?

| 패키지 이름 | 필요한 이유 |
|---|---|
| bash | 셸 스크립트 작성과 실행 |
| coreutils | mkdir, chmod, date, df 등의 기본 명령 |
| procps | ps, free, uptime 등의 상태 확인 |
| iproute2 | ip와 ss 명령으로 네트워크 상태 확인 |
| gawk | 텍스트 및 숫자 데이터 처리 |
| grep | 원하는 문자열 찾기 |
| sed | 텍스트 처리 |
| git | 소스코드 저장소 복제 및 이력 관리 |
| ca-certificates | HTTPS 인증서 검증 |
| curl | 네트워크 연결 확인 및 HTTP 요청 |
| unzip | ZIP 파일 검사 및 압축 해제 |
| file | 제공 파일 종류와 실행 파일 아키텍처 확인 |
| acl | getfacl, setfacl로 세부 접근 권한 관리 |
| python3 | 제공 Python 앱 실행에 필요한 기본 환경 |
| logrotate | 로그 용량 및 순환 관리 |
| nano | 입문자용 터미널 텍스트 편집기 |

OpenSSH 서버와 UFW 설치는 제3장에서, Cron 설치와 서비스 설정은 제9장에서 처리합니다. Node.js, npm, Docker, Codex, 별도 AI 실행기 등은 이 미션의 필수 패키지에 포함하지 않습니다.

### 실습 8 — 설치 전 현재 상태 확인

```bash
for cmd in bash ps free df ss awk grep sed git curl unzip file getfacl setfacl python3 logrotate nano; do
  if command -v "$cmd" >/dev/null 2>&1; then
    printf '[설치됨] %s\n' "$cmd"
  else
    printf '[확인 필요] %s\n' "$cmd"
  fi
done
```

- `for ... do ... done`: 여러 명령 이름을 하나씩 순서대로 확인합니다.
- `command -v "$cmd"`: 현재 반복 중인 명령을 찾습니다.
- `>/dev/null`: 화면에 필요 없는 표준 출력을 버립니다.
- `2>&1`: 오류 출력도 표준 출력과 같은 곳으로 보냅니다. 이 검사에서만 불필요한 경로 출력을 숨기는 용도입니다.
- `printf`: 결과를 한 줄씩 정리하여 보여줍니다.

### 실습 9 — APT 패키지 설치

APT(Advanced Package Tool)는 Ubuntu의 소프트웨어 설치·관리 도구입니다.

**실행 전:** 신규 Ubuntu인지 확인하고 2.4절 관리자 권한 시험이 성공했을 때만 아래 전체 블록을 붙여넣으세요. 이 블록은 실습 머신의 패키지를 설치하거나 필요한 의존성을 갱신할 수 있습니다. 기존 운영 머신에서 실행하지 않습니다.

```bash
(
  set -e
  [ "$(uname -s)" = Linux ] && [ "$(hostname)" = codyssey-linux-lab ] || {
    echo "중단: 미션 전용 Ubuntu에서만 실행하세요."
    exit 1
  }
  . /etc/os-release
  [ "$ID" = ubuntu ] || { echo "중단: Ubuntu가 아닙니다."; exit 1; }
  sudo -n true
  sudo -n apt-get update
  sudo -n env DEBIAN_FRONTEND=noninteractive apt-get install -y --no-remove \
    bash coreutils procps iproute2 gawk grep sed git ca-certificates curl \
    unzip file acl python3 logrotate nano
)
```

| 명령 또는 옵션 | 자세한 설명 |
|---|---|
| `. /etc/os-release` | 운영체제 정보 파일의 변수를 현재 실습용 셸로 읽습니다. |
| `apt-get update` | 설치 가능한 패키지 목록을 새로 받아옵니다. 전체 패키지를 업그레이드하는 명령이 아닙니다. |
| `apt-get install` | 지정한 패키지와 필요한 의존성을 설치합니다. |
| `sudo -n` | 암호 입력이 필요한 경우 즉시 실패하도록 합니다. |
| `env DEBIAN_FRONTEND=noninteractive` | 패키지 설정 단계의 대화형 질문을 줄입니다. |
| `-y` | 일반적인 설치 확인 질문에 자동으로 동의합니다. |
| `--no-remove` | 기존 패키지를 삭제해야 하는 경우 설치를 중단합니다. |
| 줄 끝의 역슬래시 | 다음 줄이 같은 명령의 연속임을 뜻합니다. |

설치 중 오류가 발생하면 출력된 이유를 확인하세요. 전체 업그레이드, 인증서 검증 해제, 관리자 암호 자동 입력, 다른 머신에서 재시도 등의 우회 방법은 사용하지 않습니다.

### 실습 10 — 설치 확인

```bash
bash --version | head -n 1
git --version
python3 --version
ss --version
getfacl --version
logrotate --version
```

각 명령은 설치된 프로그램의 버전을 출력합니다. 버전 번호는 환경에 따라 달라도 정상입니다. `head -n 1`은 첫 줄만 출력합니다.

패키지 설치가 끝났다고 해서 SSH 또는 Cron이 이미 실습 요구사항에 맞게 구성되었다는 뜻은 아닙니다. 후속 장에서 별도로 설정합니다.

## 2.6 GitHub 저장소 연결

### 개념 이해

Git은 코드 변경 이력을 관리하는 도구이며, GitHub는 Git 저장소를 인터넷에서 보관하고 협업하는 서비스입니다.

- Repository(레포지토리): 소스코드와 문서를 저장하는 공간
- Clone(복제): 원격 저장소를 현재 컴퓨터의 폴더로 다운로드
- Branch(브랜치): 독립적인 작업 흐름
- Commit(커밋): 변경 내용을 저장하는 이력 단위
- Origin: 복제할 때 등록하는 기본 원격 저장소 이름

이번 저장소는 공개 레포입니다. 읽기 전용 복제에는 GitHub 토큰이 필요하지 않습니다.

### 실습 11 — 저장소 복제 또는 기존 저장소 확인

**실행 위치: 신규 Ubuntu 터미널**

```bash
(
  set -e
  [ "$(uname -s)" = Linux ] && [ "$(hostname)" = codyssey-linux-lab ] || {
    echo "중단: 미션 전용 Ubuntu인지 확인하세요."
    exit 1
  }

  REPO_URL="https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor.git"
  REPO_DIR="$HOME/workspaces/codyssey-ai-team-tools-linux-monitor"
  mkdir -p "$HOME/workspaces"

  if [ -d "$REPO_DIR/.git" ]; then
    echo "기존 저장소를 유지합니다. 자동으로 pull하지 않습니다."
    git -C "$REPO_DIR" remote get-url origin
  elif [ -e "$REPO_DIR" ] || [ -L "$REPO_DIR" ]; then
    echo "중단: 같은 이름의 파일 또는 폴더가 이미 있습니다."
    exit 1
  else
    GIT_TERMINAL_PROMPT=0 git clone "$REPO_URL" "$REPO_DIR"
  fi

  git -C "$REPO_DIR" status --short --branch
  git -C "$REPO_DIR" remote -v
)
```

| 명령 또는 문법 | 설명 |
|---|---|
| `REPO_URL=...` | 원격 GitHub 주소를 변수에 저장합니다. |
| `REPO_DIR=...` | 로컬 저장 위치를 변수에 저장합니다. |
| `[ -d 경로 ]` | 경로가 디렉터리인지 확인합니다. |
| `[ -e 경로 ]` | 파일이나 폴더가 존재하는지 확인합니다. |
| `[ -L 경로 ]` | 심볼릭 링크인지 확인합니다. |
| `if / elif / else / fi` | 상황에 따라 기존 파일을 보호하고 다른 작업을 실행합니다. |
| `GIT_TERMINAL_PROMPT=0` | Git의 터미널 인증 입력 요청을 금지합니다. |
| `git clone` | GitHub에서 저장소를 내려받습니다. |
| `git -C 경로` | 현재 폴더를 바꾸지 않고 지정 저장소에서 Git 명령을 실행합니다. |
| `remote get-url origin` | 기존 원격 저장소 주소를 출력합니다. |
| `status --short --branch` | 현재 브랜치 및 작업 파일 변경 상태를 간단히 표시합니다. |
| `remote -v` | 원격 저장소의 가져오기 및 올리기 주소를 자세히 표시합니다. |

기존 저장소의 origin이 위 주소와 다르면 작업을 중단하세요. 주소를 자동 변경하거나 기존 파일을 삭제하지 않습니다. 원격 주소가 SSH 형식이어도 소유자와 저장소 이름이 정확히 일치하면 같은 레포일 수 있습니다.

### 실습 12 — 저장소 문서 확인

```bash
cd "$HOME/workspaces/codyssey-ai-team-tools-linux-monitor" && git status --short --branch && ls -la
```

- `cd`는 작업 디렉터리를 이동합니다.
- `&&`는 앞 단계가 성공할 때만 다음 명령을 실행합니다.
- `ls -la`는 숨김 파일을 포함한 상세 목록을 출력합니다.

정상이라면 README.md, .git, docs 등의 경로를 확인할 수 있습니다. 아직 개발하지 않은 스크립트가 없더라도 정상입니다.

GitHub에 올리는 push 작업은 이 장에서 실행하지 않습니다. 원본 앱 ZIP과 비밀 키는 Git 저장소에 넣지 마세요.

## 2.7 제공 애플리케이션 파일 준비

### 파일의 출처 및 CPU 아키텍처

원본 미션은 교육기관 제공 파일 agent-app.zip을 사용합니다. 제공 앱은 실제 관제할 대상입니다. 임의의 인터넷 사이트에서 이름이 비슷한 파일을 받거나 새 앱으로 대체하지 않습니다.

원본 안내에는 x86 및 ARM용 앱이 언급됩니다. 실제 ZIP의 파일 구성은 내려받은 자료에서 확인해야 합니다.

| Ubuntu에서 uname -m 결과 | 선택할 제공 앱 |
|---|---|
| x86_64 | Linux x86/AMD64 계열 |
| aarch64 또는 arm64 | Linux ARM64 계열 |

macOS CPU 이름보다 실제 실행할 Ubuntu의 아키텍처를 우선합니다. 실행 파일명과 설치 방법은 제6장에서 제공 파일을 확인한 후 결정합니다.

### 실습 13 — Mac에서 제공 ZIP 찾기

교육기관의 미션 자료에서 다운로드한 ZIP 파일을 Finder의 다운로드 폴더에 `agent-app.zip` 이름으로 보관합니다. 이름이 다르거나 파일이 여러 개라면 올바른 자료인지 먼저 확인합니다.

**실행 위치: macOS 터미널(필요하면 새 터미널 탭을 여세요).**

```bash
ls -lh "$HOME/Downloads/agent-app.zip"
```

- `ls -l`은 파일의 상세 정보, `-h`는 읽기 쉬운 파일 크기를 표시합니다.
- 파일이 없으면 다운로드 위치와 이름을 확인합니다. 파일을 확보하기 전에는 앱 관련 단계를 완료로 처리하지 않습니다.

### 실습 14 — 신규 Ubuntu로 ZIP 복사

아래 블록은 원본 파일이 존재하고 대상 머신 이름이 확인되며, 대상 파일이 없을 때만 복사합니다. 이미 같은 이름의 파일이 있으면 기존 파일을 보존합니다.

**실행 위치: macOS 터미널**

```bash
(
  set -e
  SRC="$HOME/Downloads/agent-app.zip"
  [ -f "$SRC" ] || { echo "중단: 제공 ZIP을 다운로드하세요."; exit 1; }
  [ "$(orb -m codyssey-linux-lab hostname)" = codyssey-linux-lab ] || {
    echo "중단: 신규 실습 머신을 확인하세요."
    exit 1
  }
  LAB_HOME=$(orb -m codyssey-linux-lab printenv HOME)
  [ -n "$LAB_HOME" ] || { echo "중단: Ubuntu 홈 경로 확인 실패"; exit 1; }
  DEST="$LAB_HOME/mission-inputs/b4-1"

  orb -m codyssey-linux-lab mkdir -p "$DEST"
  if orb -m codyssey-linux-lab test -e "$DEST/agent-app.zip" || orb -m codyssey-linux-lab test -L "$DEST/agent-app.zip"; then
    echo "중단: 기존 ZIP을 보존합니다. 파일 출처와 내용을 확인하세요."
    exit 1
  fi

  orb push -m codyssey-linux-lab "$SRC" "$DEST/"
  orb -m codyssey-linux-lab ls -lh "$DEST/agent-app.zip"
)
```

| 명령어 | 설명 |
|---|---|
| `[ -f "$SRC" ]` | 복사할 원본이 일반 파일인지 확인합니다. |
| `orb -m ... printenv HOME` | 지정한 Ubuntu 머신의 홈 디렉터리 값을 가져옵니다. |
| `[ -n "$LAB_HOME" ]` | 값이 빈 문자열이 아닌지 확인합니다. |
| `orb -m ... mkdir -p` | 지정한 머신에서 필요한 폴더를 만듭니다. |
| `test -e`, `test -L` | 대상 파일이나 링크가 이미 있는지 확인합니다. |
| `orb push -m ...` | Mac에서 선택한 Linux 머신으로 파일을 복사합니다. Git push와는 다른 명령입니다. |
| `orb -m ... ls -lh` | 복사된 파일의 크기와 이름을 확인합니다. |

명령줄 전송이 지원되지 않으면 `orb push --help`로 현재 버전의 옵션을 확인하세요. OrbStack Finder 통합에서 신규 머신의 홈 폴더를 찾아 mission-inputs/b4-1에 복사하는 방법도 있습니다. 기존 운영 머신의 폴더로 복사하지 않습니다.

### 실습 15 — ZIP 무결성과 구성 확인

**실행 위치: 신규 Ubuntu 터미널**

```bash
(
  set -e
  ZIP="$HOME/mission-inputs/b4-1/agent-app.zip"
  [ -f "$ZIP" ] || { echo "중단: 제공 ZIP이 없습니다."; exit 1; }
  file "$ZIP"
  sha256sum "$ZIP"
  unzip -t "$ZIP"
  unzip -l "$ZIP"
)
```

| 명령어 | 설명 |
|---|---|
| `file` | 파일의 실제 형식을 확인합니다. |
| `sha256sum` | 파일 내용에 대한 SHA-256 해시(디지털 지문)를 계산합니다. |
| `unzip -t` | ZIP 내부 데이터를 검사하며 압축을 풀지 않습니다. |
| `unzip -l` | ZIP 안에 포함된 파일 이름과 크기를 표시합니다. |

무결성 검사에서 오류가 없어야 합니다. SHA-256 값은 교육기관이 공개한 기준 해시가 있을 때 그 값과 비교해야 출처 측 무결성을 검증할 수 있습니다. 해시를 계산했다는 사실만으로 파일의 안전성이 보장되지는 않습니다.

이 장에서는 압축을 풀거나 앱을 실행하지 않습니다. 제6장에서 절대경로, 상위 폴더 이동 경로, 링크 등 위험한 ZIP 항목이 없는지 확인한 뒤 앱을 배치합니다.

## 2.8 개발환경 정상 작동 확인

### 실습 16 — 종합 준비 상태 점검

**실행 위치: 신규 Ubuntu 터미널**

아래 블록은 시스템 환경과 필요한 명령, Git 저장소 및 제공 앱 자료를 조회합니다. 패키지를 설치하거나 서비스를 변경하지 않습니다. 모든 항목이 준비되었는지 콘솔에서 확인할 수 있습니다.

```bash
(
  MISSING=0
  REPO_DIR="$HOME/workspaces/codyssey-ai-team-tools-linux-monitor"
  ZIP="$HOME/mission-inputs/b4-1/agent-app.zip"

  if [ "$(uname -s)" != Linux ] || [ "$(hostname)" != codyssey-linux-lab ]; then
    echo "[STOP] 미션 전용 Ubuntu를 선택하세요."
    exit 1
  fi

  printf '\n=== 운영체제 ===\n'
  . /etc/os-release
  printf '%s\n' "$PRETTY_NAME"
  if [ "$ID" != ubuntu ] || [ "$VERSION_ID" != 24.04 ]; then
    echo "[확인 필요] 교재 기준 Ubuntu 24.04와 다릅니다."
    MISSING=$((MISSING + 1))
  fi

  printf '\n=== 명령어 ===\n'
  for cmd in bash ps free df ss awk grep sed git curl unzip file sha256sum getfacl setfacl python3 logrotate nano; do
    if command -v "$cmd" >/dev/null 2>&1; then
      printf '[OK] %s\n' "$cmd"
    else
      printf '[확인 필요] %s\n' "$cmd"
      MISSING=$((MISSING + 1))
    fi
  done

  printf '\n=== Git 저장소 ===\n'
  if [ -d "$REPO_DIR/.git" ] && git -C "$REPO_DIR" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    ORIGIN=$(git -C "$REPO_DIR" remote get-url origin 2>/dev/null || true)
    case "$ORIGIN" in
      https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor.git|https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor|git@github.com:MetaStudy999/codyssey-ai-team-tools-linux-monitor.git)
        echo "[OK] 올바른 원격 저장소"
        ;;
      *)
        echo "[확인 필요] origin 주소가 교재와 다릅니다."
        MISSING=$((MISSING + 1))
        ;;
    esac
    git -C "$REPO_DIR" status --short --branch
  else
    echo "[확인 필요] Git 저장소 미준비"
    MISSING=$((MISSING + 1))
  fi

  printf '\n=== 제공 앱 파일 ===\n'
  if [ -f "$ZIP" ] && unzip -tq "$ZIP"; then
    echo "[OK] 제공 ZIP 존재 및 압축 무결성 확인"
  else
    echo "[확인 필요] 제공 ZIP 또는 압축 무결성"
    MISSING=$((MISSING + 1))
  fi

  printf '\n=== 시스템 자원 ===\n'
  free -h
  df -h /

  printf '\n확인 필요 항목: %s개\n' "$MISSING"
  if [ "$MISSING" -eq 0 ]; then
    echo "[READY] 제2장 기본 개발환경 준비 확인"
  else
    echo "[NOT READY] 위 확인 필요 항목을 해결하세요."
    exit 1
  fi
)
```

| 새 문법 | 설명 |
|---|---|
| `MISSING=0` | 준비되지 않은 항목을 세는 숫자 변수를 초기화합니다. |
| `$((MISSING + 1))` | 현재 숫자에 1을 더합니다. |
| `!=` | 두 문자열이 다른지를 검사합니다. |
| `case ... esac` | 여러 가능한 문자열 중 일치하는 경우를 선택합니다. |
| `git rev-parse --is-inside-work-tree` | 현재 경로가 Git 작업 트리인지 확인합니다. |
| `unzip -tq` | ZIP 데이터를 검사하되 출력을 간단하게 표시합니다. |
| `-eq` | 정수 값이 같은지를 비교합니다. |

READY는 이 블록에서 확인한 기본 개발환경이 준비되었다는 의미입니다. 미션 전체가 완료되었다거나 SSH·방화벽·앱·Cron이 실제 검증되었다는 의미는 아닙니다.

제공 ZIP이 아직 없다면 해당 상태는 NOT READY로 남기는 것이 맞습니다. 자료 확보 전에도 앞 장의 읽기 실습을 복습할 수 있습니다.

### 문제 해결

| 현상 | 해결 방법 |
|---|---|
| orb 명령이 없음 | macOS 터미널인지 확인하고 OrbStack 설치 및 CLI 등록 상태를 점검합니다. |
| 머신 이름 중복 | 기존 머신 용도를 확인합니다. 삭제하거나 초기화하지 않습니다. |
| Ubuntu가 아닌 환경 | macOS에서 orb -m codyssey-linux-lab으로 명시적으로 접속합니다. |
| sudo -n 실패 | 해당 머신의 관리자 권한 및 기관 정책을 확인합니다. 암호를 자동 입력하지 않습니다. |
| APT 네트워크 오류 | 인터넷 연결, DNS, 저장소 주소, 시스템 시간을 확인합니다. 인증서 검증은 해제하지 않습니다. |
| APT 잠금 오류 | 다른 패키지 설치가 진행 중인지 확인합니다. 잠금 파일을 강제로 삭제하지 않습니다. |
| Git clone 실패 | 공개 레포 주소, 연결 상태, 목적지 폴더 유무를 확인합니다. 토큰을 문서에 넣지 않습니다. |
| ZIP 파일 없음 | 교육기관 원본 자료를 확보합니다. 임의 샘플로 대체하지 않습니다. |
| ZIP 검사 실패 | 제공 자료를 다시 내려받아 별도 파일로 비교합니다. 원본을 즉시 덮어쓰지 않습니다. |
| PID 1이 systemd가 아님 | 후속 서비스 관리 방식을 확인합니다. 필요하면 독립 Ubuntu VM을 준비합니다. |
| 방화벽 기능이 지원되지 않음 | 제3장에서 해당 머신의 지원 여부를 확인합니다. 기존 운영 환경을 변경하지 않고 필요 시 독립 VM을 사용합니다. |

### 제2장 마무리

- macOS와 Ubuntu 터미널을 구분했습니다.
- 별도 실습 머신을 생성하는 방법을 이해했습니다.
- 필요한 리눅스 개발 도구를 준비했습니다.
- GitHub 레포와 제공 앱 자료의 위치를 정리했습니다.
- 기존 MCP 운영 환경의 설정은 변경하지 않았습니다.

다음 장은 제3장 서버 보안 및 네트워크 설정입니다. SSH 포트와 방화벽 변경은 신규 머신의 네트워크 특성, 현재 연결 경로, 복구 수단을 확인한 후 실행합니다.

제2장 문서는 학습용 안내입니다. 실제 학교 iMac에서 실행한 결과는 학습자가 확인해야 합니다.

### 참고 문서

- [OrbStack 공식 빠른 시작](https://docs.orbstack.dev/quick-start)
- [Linux 머신 생성 및 자원 설정](https://docs.orbstack.dev/machines/)
- [Ubuntu 배포판 버전 선택](https://docs.orbstack.dev/machines/distros)
- [OrbStack 명령과 파일 전송](https://docs.orbstack.dev/machines/commands)
- [OrbStack 시스템 요구사항 FAQ](https://docs.orbstack.dev/faq)

[전체 따라하기 목차로 돌아가기](../README.md)
