# 제6장. 애플리케이션 실행 환경 구축

> 미션 B4-1 — Linux Monitor(리눅스 시스템 관제 및 자동화)
>
> 대상: Linux와 Python 애플리케이션 실행을 처음 배우는 입문자
>
> 목표: 교육기관 제공 앱을 일반 사용자 agent-admin으로 실행하고 시작 점검 5단계, Agent READY 및 TCP 15034 연결 대기 상태를 확인한다.

[전체 목차](../README.md) | [이전 장: 제5장 디렉터리 및 접근 권한 관리](CH05-DIRECTORY-ACCESS-PERMISSIONS.md)

## 시작하기 전에

제2장에서 준비한 미션 전용 Ubuntu 머신 codyssey-linux-lab에서만 실습합니다. 제3장의 SSH·방화벽, 제4장의 사용자·그룹, 제5장의 디렉터리 권한 설정이 완료되어 있어야 합니다.

**원본 제공 ZIP 파일의 실제 내용은 이 교재 작성 시 직접 열람하지 못했습니다.** 따라서 파일 이름이나 의존성, HTTP API(프로그램 간 통신 인터페이스) 주소를 추정하여 고정하지 않습니다. 실습자는 제공된 파일을 직접 확인하고 아래 분기 중 맞는 방법을 사용합니다.

| 항목 | 요구사항 |
|---|---|
| 제공 자료 | agent-app.zip |
| 실행 사용자 | agent-admin (Root 실행 금지) |
| 앱 포트 | TCP 15034 |
| 연결 대기 주소 | 0.0.0.0:15034 |
| 성공 메시지 | 시작 점검 5단계 [OK], Agent READY |
| 종료 방법 | Ctrl+C |
| 실습 머신 | codyssey-linux-lab |

- 코드 블록의 복사 버튼으로 명령만 복사합니다. 예상 결과는 입력하지 않습니다.
- 터미널 A는 앱을 실행할 창, 터미널 B는 상태를 확인할 창입니다.
- 기존 운영 MCP·터널·Codex 머신의 설정과 프로그램은 변경하지 않습니다.
- 관리자 명령은 sudo -n을 사용합니다. 관리자 암호가 필요하면 중단하며 우회하지 않습니다.
- 제공 자료는 교육기관에서 받은 신뢰할 수 있는 파일만 사용합니다. 공개 GitHub에 ZIP, 앱 바이너리, 로그, 키 파일을 임의로 올리지 않습니다.
- 앱은 모든 IPv4 인터페이스에서 연결을 기다리는 것이 미션 요구사항입니다. 승인된 사설 실습망에서만 실행하고 인터넷 공개·포트 포워딩은 하지 않습니다.
- 자동화 스크립트는 원본 요구사항대로 Bash로 작성합니다. 아래 Python 코드는 ZIP 검사·안전한 압축 해제 및 연결 확인을 위한 개발 준비 도구이며 관제 스크립트가 아닙니다.

## 장별 세부 목차

- [6.1 제공 애플리케이션 구조 이해](#61-제공-애플리케이션-구조-이해)
- [6.2 agent-app.zip 압축 해제](#62-agent-appzip-압축-해제)
- [6.3 애플리케이션 파일 배치](#63-애플리케이션-파일-배치)
- [6.4 AGENT_HOME 환경 변수 설정](#64-agent_home-환경-변수-설정)
- [6.5 AGENT_PORT 환경 변수 설정](#65-agent_port-환경-변수-설정)
- [6.6 AGENT_UPLOAD_DIR 환경 변수 설정](#66-agent_upload_dir-환경-변수-설정)
- [6.7 AGENT_KEY_PATH 환경 변수 설정](#67-agent_key_path-환경-변수-설정)
- [6.8 AGENT_LOG_DIR 환경 변수 설정](#68-agent_log_dir-환경-변수-설정)
- [6.9 테스트용 API 키 파일 생성](#69-테스트용-api-키-파일-생성)
- [6.10 일반 사용자 권한으로 앱 실행](#610-일반-사용자-권한으로-앱-실행)
- [6.11 시작 점검(Boot Sequence) 5단계 확인](#611-시작-점검boot-sequence-5단계-확인)
- [6.12 Agent READY 확인](#612-agent-ready-확인)
- [6.13 TCP 15034 포트 실행 확인](#613-tcp-15034-포트-실행-확인)

## 6.1 제공 애플리케이션 구조 이해

### 개념 이해

앱은 우리가 상태를 감시할 대상입니다. 미션의 핵심은 새 Python 서버를 만드는 것이 아니라 제공 앱의 실행 환경을 구축하고 이후 Bash로 관제하는 것입니다.

```mermaid
flowchart TD
    ZIP["교육기관 제공 agent-app.zip"] --> CHECK["압축 검사 / 아키텍처 확인"]
    CHECK --> APP["agent-admin 권한으로 제공 앱 실행"]
    ENV["환경 변수 5개"] --> APP
    KEY["테스트 키 파일"] --> APP
    DIR["공유 폴더 / 로그 폴더"] --> APP
    APP --> BOOT["Boot Sequence 5단계"]
    BOOT --> READY["Agent READY"]
    READY --> TCP["0.0.0.0:15034 LISTEN"]
    TCP --> MON["제7장 monitor.sh 관제"]
```

| 용어 | 쉬운 설명 |
|---|---|
| Python 소스 | .py 파일로 작성된 프로그램. 일반적으로 python3으로 실행합니다. |
| 실행 파일(Binary) | 특정 운영체제·CPU에서 실행하도록 빌드된 파일 |
| CPU 아키텍처 | CPU 명령어 구조. Linux x86_64와 aarch64는 구분합니다. |
| 환경 변수(Environment Variable) | 프로그램 시작 시 전달하는 설정 이름과 값 |
| PID(Process ID) | 실행 중인 프로그램을 식별하는 번호 |
| Boot Sequence | 프로그램이 시작하면서 필수 조건을 확인하는 순서 |
| LISTEN | 서버가 네트워크 접속을 기다리는 상태 |

원본 안내는 x86 및 ARM64용 자료를 언급합니다. Linux에서 uname -m이 x86_64라면 Linux x86/AMD64, aarch64라면 Linux ARM64용 파일을 선택합니다. ZIP 내부의 실제 파일 형식과 교육기관 설명을 우선합니다.

### 실습 1 — 전용 머신 접속

**macOS 터미널 A:**

```bash
orb list
orb -m codyssey-linux-lab
```

orb list는 머신 목록을 출력하며 -m은 대상 머신을 지정합니다. 독립 VM을 사용하는 경우 해당 VM 콘솔을 직접 엽니다.

**이후 Ubuntu 터미널 A:**

```bash
hostname
whoami
uname -s
uname -m
python3 --version
id agent-admin
id agent-dev
id agent-test
```

| 명령 | 설명 |
|---|---|
| hostname | 현재 머신 이름 확인 |
| whoami | 현재 사용자 확인 |
| uname -s | Linux 여부 확인 |
| uname -m | CPU 아키텍처 확인 |
| python3 --version | Python 설치 및 버전 확인 |
| id 사용자 | 해당 사용자의 UID와 그룹 확인 |

예상 상태: codyssey-linux-lab, Linux, 제4장의 사용자 및 그룹 존재. 현재 진행자 계정은 일반 사용자여야 합니다.

### 실습 2 — 공통 안전 검사와 경로 준비

아래를 Ubuntu 터미널 A의 Bash에서 실행합니다. 새 창에서는 함수를 다시 정의합니다.

```bash
AGENT_HOME=/home/agent-admin/agent-app
INPUT_ZIP="$HOME/mission-inputs/b4-1/agent-app.zip"

lab_guard() {
  [ "$(uname -s)" = Linux ] &&
  [ "$(hostname)" = codyssey-linux-lab ] &&
  [ "$(id -u)" != 0 ] &&
  grep -qx 'ID=ubuntu' /etc/os-release &&
  sudo -n true || {
    echo "[STOP] 전용 Ubuntu 및 관리자 권한 확인 필요" >&2
    return 1
  }
}

lab_guard && echo "[OK] 실습 대상 확인"
```

- 변수 대입은 등호 앞뒤에 공백을 넣지 않습니다.
- $HOME은 현재 실습 진행자의 홈입니다. AGENT_HOME은 앱 운영 계정의 별도 홈 아래에 있는 경로입니다.
- &&는 앞 명령이 성공한 경우만 다음 명령을 실행합니다.
- sudo -n true는 설정 변경 없이 관리자 권한을 확인합니다.
- 함수가 실패하면 다음 변경 절차를 실행하지 않습니다.

### 실습 3 — 제5장 권한 확인

```bash
lab_guard &&
sudo -n stat -c '%a %U:%G %n' "$AGENT_HOME" "$AGENT_HOME/upload_files" "$AGENT_HOME/api_keys" "$AGENT_HOME/bin" /var/log/agent-app &&
sudo -n getfacl -p /home/agent-admin "$AGENT_HOME/upload_files" "$AGENT_HOME/api_keys" /var/log/agent-app
```

stat은 숫자 권한과 소유자·그룹을 보여주고 getfacl은 접근 제어 목록을 출력합니다.

| 경로 | 제5장 설정 |
|---|---|
| AGENT_HOME | agent-admin:agent-common, 2710 |
| upload_files | agent-admin:agent-common, 2770 |
| api_keys | agent-admin:agent-core, 2770 |
| bin | agent-dev:agent-core, 2750 |
| /var/log/agent-app | agent-admin:agent-core, 2770 |

상위 홈 통과 권한과 기본 ACL도 제5장과 일치해야 합니다. agent-test가 보안 경로나 로그에 접근하면 먼저 제5장으로 돌아가 수정하세요.

## 6.2 agent-app.zip 압축 해제

### 실습 4 — 원본 ZIP 파일 확인

**Ubuntu 터미널 A:**

```bash
ls -lh "$INPUT_ZIP"
file "$INPUT_ZIP"
sha256sum "$INPUT_ZIP"
unzip -l "$INPUT_ZIP"
```

| 명령 | 설명 |
|---|---|
| ls -lh | 파일 존재 및 크기 확인 |
| file | 실제 파일 종류 확인 |
| sha256sum | 파일의 SHA-256 디지털 지문 계산 |
| unzip -l | 압축을 풀지 않고 파일 목록 확인 |

제공 자료가 없다면 제2장 2.7절에 따라 교육기관 원본을 확보합니다. SHA-256 값은 제공처의 공식 해시와 비교할 수 있을 때 출처 측 무결성 검증에 사용합니다. 해시 계산만으로 신뢰성을 증명할 수 없습니다.

### 실습 5 — 안전한 임시 작업 공간 준비

ZIP은 바로 운영 디렉터리에 풀지 않습니다. 새 작업 공간을 만들고 원본을 복사합니다. 아래 블록은 최초 실행 기준이며 기존 경로가 있으면 중단합니다.

```bash
STAGE=/home/agent-admin/b4-1-app-stage
(
  set -e
  lab_guard
  [ -f "$INPUT_ZIP" ] && [ ! -L "$INPUT_ZIP" ]
  [ "$(sudo -n stat -c '%U:%G:%a' "$AGENT_HOME")" = agent-admin:agent-common:2710 ]
  if sudo -n test -e "$STAGE" || sudo -n test -L "$STAGE"; then
    echo "[STOP] 기존 작업 공간을 보존합니다."
    exit 1
  fi
  sudo -n -u agent-admin -H -- mkdir -m 700 "$STAGE"
  sudo -n install -o agent-admin -g agent-admin -m 600 "$INPUT_ZIP" "$STAGE/agent-app.zip"
  sudo -n -u agent-admin -- mkdir -m 700 "$STAGE/extracted"
  sudo -n -u agent-admin -- sha256sum "$STAGE/agent-app.zip"
)
```

| 명령/옵션 | 설명 |
|---|---|
| STAGE | 임시 배치 경로를 저장하는 셸 변수 |
| test -L | 심볼릭 링크인지 검사 |
| mkdir -m 700 | 소유자만 접근 가능한 폴더 생성 |
| sudo -u agent-admin -H | 운영 사용자로 실행하고 HOME을 그 사용자의 홈으로 설정 |
| install -o ... -g ... -m 600 | 파일 복사와 동시에 소유자, 그룹, 권한 지정 |
| 600 | 소유자 읽기·쓰기만 허용 |

원본 ZIP은 그대로 유지됩니다. 복사한 파일의 해시가 앞서 읽은 원본과 같아야 합니다.

### 실습 6 — ZIP 항목 검사 및 압축 해제

압축 파일에는 상위 폴더 이동 경로(..), 절대 경로, 심볼릭 링크, 예상보다 큰 압축 해제 데이터 등이 들어갈 수 있습니다. 따라서 아래 예제는 허용된 일반 파일과 디렉터리만 새 빈 폴더에 풀도록 제한합니다.

**Ubuntu 터미널 A에서 아래 전체 블록을 복사합니다.** Python은 제공 파일 준비용으로만 사용합니다.

```bash
lab_guard &&
sudo -n -u agent-admin -H -- python3 - "$STAGE/agent-app.zip" "$STAGE/extracted" <<'PY'
import os
import shutil
import stat
import sys
from pathlib import Path
from zipfile import ZipFile

archive = Path(sys.argv[1])
dest = Path(sys.argv[2])

if not dest.is_dir() or dest.is_symlink() or any(dest.iterdir()):
    raise SystemExit("STOP: extraction directory must be empty")

# 학습용 보호 한도: 파일 10,000개, 압축 해제 데이터 합계 1 GiB
MAX_FILES = 10000
MAX_BYTES = 1024 ** 3
os.umask(0o077)

with ZipFile(archive) as z:
    entries = z.infolist()
    if len(entries) > MAX_FILES or sum(i.file_size for i in entries) > MAX_BYTES:
        raise SystemExit("STOP: archive exceeds lab size limits")

    seen = set()
    plan = []
    for entry in entries:
        raw = entry.filename
        parts = raw.rstrip("/").split("/")
        mode = entry.external_attr >> 16
        kind = stat.S_IFMT(mode)
        if (
            not raw or raw.startswith("/") or chr(92) in raw
            or any(p in ("", ".", "..") for p in parts)
            or ":" in parts[0]
            or any(ord(c) < 32 or ord(c) == 127 for c in raw)
            or kind not in (0, stat.S_IFREG, stat.S_IFDIR)
            or (kind == stat.S_IFDIR and not entry.is_dir())
            or (kind == stat.S_IFREG and entry.is_dir())
            or entry.flag_bits & 1
        ):
            raise SystemExit(f"STOP: unsupported entry: {raw!r}")
        target = dest.joinpath(*parts)
        if target in seen:
            raise SystemExit(f"STOP: duplicate entry: {raw!r}")
        seen.add(target)
        plan.append((entry, target))

    bad = z.testzip()
    if bad is not None:
        raise SystemExit(f"STOP: archive CRC error: {bad!r}")

    for entry, target in plan:
        if entry.is_dir():
            target.mkdir(parents=True, exist_ok=True)
        else:
            target.parent.mkdir(parents=True, exist_ok=True)
            with z.open(entry) as src, target.open("xb") as out:
                shutil.copyfileobj(src, out)
            # 원본 실행 비트가 있을 때만 소유자 실행을 허용
            target.chmod(0o700 if (entry.external_attr >> 16) & 0o111 else 0o600)

print("OK: extracted into", dest)
PY
```

| 구성 | 설명 |
|---|---|
| python3 - | Python 코드를 표준 입력에서 받아 실행 |
| <<'PY' | Here Document(여러 줄 입력). 마지막 PY까지 그대로 전달 |
| sys.argv | 명령줄에서 받은 ZIP과 목적지 경로 |
| ZipFile.infolist | ZIP 내부 항목과 크기 조회 |
| stat.S_IFMT | 파일 종류를 확인 |
| testzip | 압축 데이터의 CRC(오류 검사용 값)를 검사 |
| open("xb") | 새 파일만 생성. 이미 있는 파일은 덮어쓰지 않음 |
| chmod | 소유자만 읽기·쓰기 또는 실행하도록 제한 |

1GiB 및 10,000개 제한은 교재의 임시 보호 정책이며 미션 원본의 요구사항은 아닙니다. 정식 제공 자료가 제한보다 크다면 담당자와 확인 후 조정합니다. 암호화된 ZIP이나 링크가 포함된 ZIP은 이 예제에서 중단합니다. 실패 후 부분 파일이 남을 수 있으므로 기존 폴더를 강제로 지우지 말고 별도 경로를 준비하거나 담당자와 확인합니다.

### 실습 7 — 압축 해제 결과 확인

```bash
sudo -n -u agent-admin -- find "$STAGE/extracted" -maxdepth 3 -type f -print
sudo -n -u agent-admin -- find "$STAGE/extracted" -maxdepth 3 -type f -exec file -- {} +
```

- find는 조건에 해당하는 파일을 찾습니다.
- -maxdepth 3은 검색 깊이를 제한합니다.
- -type f는 일반 파일만 대상으로 합니다.
- -exec file -- {} +는 발견한 파일의 형식을 확인합니다.

README, Python 파일, Linux ELF(실행 파일 형식), requirements.txt 등이 있는지 살펴보세요. 실제 자료에 없는 파일을 있다고 가정하지 않습니다.

## 6.3 애플리케이션 파일 배치

### 개념 이해

제5장에서 이미 만든 upload_files, api_keys, bin을 덮어쓰지 않기 위해 제공 앱의 전체 파일 묶음을 AGENT_HOME/runtime에 배치합니다. 이 경로는 교재가 선택한 구현 방식이며 미션 원본이 특정 앱 파일 배치 경로를 요구하는 것은 아닙니다. 제공 앱의 공식 설명이 다른 배치 구조를 요구하면 해당 설명을 검토한 뒤 실습 구조를 조정합니다.

### 실습 8 — 전체 제공 파일을 안전하게 배치

```bash
(
  set -e
  lab_guard
  [ "$(sudo -n stat -c '%U:%G:%a' "$AGENT_HOME")" = agent-admin:agent-common:2710 ]
  sudo -n test -d "$STAGE/extracted" && ! sudo -n test -L "$STAGE/extracted"
  if sudo -n test -e "$AGENT_HOME/runtime" || sudo -n test -L "$AGENT_HOME/runtime"; then
    echo "[STOP] 기존 앱 배치 경로를 보존합니다."
    exit 1
  fi
  sudo -n -u agent-admin -- mv -T -- "$STAGE/extracted" "$AGENT_HOME/runtime"
  sudo -n -u agent-admin -- chmod 700 "$AGENT_HOME/runtime"
  sudo -n -u agent-admin -- find "$AGENT_HOME/runtime" -maxdepth 3 -type f -print
)
```

- mv -T는 목적지를 새 디렉터리 경로로 처리합니다.
- 기존 경로가 있으면 먼저 중단하므로 덮어쓰지 않습니다.
- runtime은 agent-admin만 접근하도록 설정합니다. agent-dev가 스크립트를 작성할 bin 권한에는 영향이 없습니다.
- 앱 자료의 상대 경로를 보존합니다. 실행 파일 하나만 임의 복사하여 의존 파일을 누락하지 않습니다.

제공 앱 ZIP 복사본은 stage에 남아 있으므로 재검토할 수 있습니다. Git 저장소와 runtime은 별도 위치입니다.

### 실습 9 — 실행 파일 및 의존성 선택

```bash
uname -m
sudo -n -u agent-admin -- find "$AGENT_HOME/runtime" -type f \( -name '*.py' -o -name 'requirements.txt' -o -iname 'readme*' -o -name 'agent-app-linux*' \) -print
```

find의 괄호와 -o는 여러 조건을 OR(또는)로 묶습니다. 파일 이름 패턴은 실제 ZIP의 목록을 확인하기 위한 예시이며, 존재를 보장하지 않습니다.

| 확인된 형식 | 실행 방식 |
|---|---|
| 교육기관에서 지정한 Python 진입 파일 | python3 파일경로 |
| 해당 CPU용 Linux ELF 실행 파일 | 파일경로 직접 실행 |
| 별도 패키지·라이브러리 필요 | 제공 README의 정식 설치 절차 확인 |
| Mac용 또는 아키텍처가 맞지 않는 실행 파일 | 실행 중단, 올바른 Linux 자료 확보 |

Python 의존성이 필요한 경우에만 제공 README와 requirements.txt를 직접 확인합니다. 검증된 자료에 한해 일반 운영 사용자 소유 가상환경(venv, 프로젝트별 Python 환경)을 사용하세요. 확인되지 않은 설치 스크립트나 sudo pip install, --break-system-packages 등은 실행하지 않습니다. 의존성 목록과 ZIP이 직접 확인되지 않았으므로 이 교재는 패키지 목록을 추정하여 설치하지 않습니다.

## 6.4 AGENT_HOME 환경 변수 설정

### 실습 10 — 일반 운영 사용자 셸로 이동

**Ubuntu 터미널 A:**

```bash
lab_guard &&
sudo -n -u agent-admin -H -- bash --noprofile --norc
```

이후 터미널 A는 agent-admin의 셸입니다. --noprofile과 --norc는 기존 시작 설정을 자동 실행하지 않도록 합니다. exit으로 이전 실습 진행자 셸에 돌아갈 수 있습니다.

```bash
whoami
id
printf '%s\n' "$HOME"
export AGENT_HOME=/home/agent-admin/agent-app
printf 'AGENT_HOME=%s\n' "$AGENT_HOME"
test -d "$AGENT_HOME" && echo "[OK] 앱 기본 경로"
```

- export는 환경 변수를 이후 실행되는 자식 프로그램에도 전달합니다.
- test -d는 지정 경로가 디렉터리인지 확인합니다.
- printf의 %s는 문자열을 출력할 자리입니다.

whoami는 반드시 agent-admin이어야 합니다. UID 0이면 앱 실행 금지입니다.

## 6.5 AGENT_PORT 환경 변수 설정

### 실습 11 — 앱 포트 지정

**agent-admin 셸:**

```bash
export AGENT_PORT=15034
printf 'AGENT_PORT=%s\n' "$AGENT_PORT"
```

환경 변수는 설정값을 전달할 뿐 실제 포트를 열지 않습니다. 앱을 실행해야 연결 대기가 시작됩니다.

## 6.6 AGENT_UPLOAD_DIR 환경 변수 설정

### 실습 12 — 공유 디렉터리 지정

```bash
export AGENT_UPLOAD_DIR="$AGENT_HOME/upload_files"
printf 'AGENT_UPLOAD_DIR=%s\n' "$AGENT_UPLOAD_DIR"
test -d "$AGENT_UPLOAD_DIR" &&
test -r "$AGENT_UPLOAD_DIR" &&
test -w "$AGENT_UPLOAD_DIR" &&
test -x "$AGENT_UPLOAD_DIR" &&
echo "[OK] 공유 디렉터리 읽기·쓰기·통과 가능"
```

큰따옴표는 경로 전체를 하나의 인수로 전달합니다. test -r, -w, -x는 현재 사용자의 실제 접근 권한을 검사합니다.

## 6.7 AGENT_KEY_PATH 환경 변수 설정

### 실습 13 — 테스트 키 파일 경로 지정

```bash
export AGENT_KEY_PATH="$AGENT_HOME/api_keys/t_secret.key"
printf 'AGENT_KEY_PATH=%s\n' "$AGENT_KEY_PATH"
test -d "$(dirname "$AGENT_KEY_PATH")" &&
test -w "$(dirname "$AGENT_KEY_PATH")" &&
echo "[OK] 키 저장 디렉터리 준비"
```

dirname은 파일 경로에서 상위 디렉터리만 반환합니다. 이 절에서는 파일 경로를 지정할 뿐 키 값은 제6.9절에서 기록합니다.

## 6.8 AGENT_LOG_DIR 환경 변수 설정

### 실습 14 — 로그 저장 경로 지정

```bash
export AGENT_LOG_DIR=/var/log/agent-app
printf 'AGENT_LOG_DIR=%s\n' "$AGENT_LOG_DIR"
test -d "$AGENT_LOG_DIR" &&
test -w "$AGENT_LOG_DIR" &&
test -x "$AGENT_LOG_DIR" &&
echo "[OK] 로그 디렉터리 준비"
```

### 실습 15 — 환경 변수 5개를 별도 파일에 저장

현재 셸에서 export한 값은 셸이 종료되면 사라집니다. 다음 실행에서도 동일한 설정을 적용하기 위해 운영 사용자 홈에 b4-1-agent.env 파일을 만듭니다. .profile이나 .bashrc 전체를 변경하지 않습니다.

```bash
(
  set -e
  [ "$(hostname)" = codyssey-linux-lab ] && [ "$(whoami)" = agent-admin ]
  ENV_FILE="$HOME/b4-1-agent.env"
  if [ -e "$ENV_FILE" ] || [ -L "$ENV_FILE" ]; then
    echo "[STOP] 기존 환경 변수 파일을 보존합니다."
    exit 1
  fi
  umask 077
  set -o noclobber
  cat > "$ENV_FILE" <<'ENV'
export AGENT_HOME=/home/agent-admin/agent-app
export AGENT_PORT=15034
export AGENT_UPLOAD_DIR="$AGENT_HOME/upload_files"
export AGENT_KEY_PATH="$AGENT_HOME/api_keys/t_secret.key"
export AGENT_LOG_DIR=/var/log/agent-app
ENV
  chmod 600 "$ENV_FILE"
  bash -n "$ENV_FILE"
  ls -l "$ENV_FILE"
)
```

| 문법 | 설명 |
|---|---|
| umask 077 | 새 파일의 기타 사용자 접근 제한 |
| set -o noclobber | 일반 출력 리다이렉션으로 기존 파일을 덮어쓰지 않음 |
| cat <<'ENV' | 여러 줄의 내용을 그대로 전달 |
| bash -n | Bash 문법만 검사하고 실행하지 않음 |
| chmod 600 | 운영 사용자만 읽고 쓸 수 있도록 설정 |

기존 파일이 이미 있으면 소유권과 내용을 직접 확인합니다. 정상적인 본인 파일인 경우에만 재사용합니다. 환경 변수 파일에 실제 비밀 키 값은 저장하지 않습니다.

### 실습 16 — 환경 변수 적용 및 확인

```bash
source "$HOME/b4-1-agent.env"
printf 'AGENT_HOME=%s\n' "$AGENT_HOME"
printf 'AGENT_PORT=%s\n' "$AGENT_PORT"
printf 'AGENT_UPLOAD_DIR=%s\n' "$AGENT_UPLOAD_DIR"
printf 'AGENT_KEY_PATH=%s\n' "$AGENT_KEY_PATH"
printf 'AGENT_LOG_DIR=%s\n' "$AGENT_LOG_DIR"
```

source는 신뢰할 수 있는 본인 설정 파일을 현재 셸에서 읽고 실행합니다. 외부에서 받은 불명확한 파일은 source하지 않습니다.

예상 결과:

```text
AGENT_HOME=/home/agent-admin/agent-app
AGENT_PORT=15034
AGENT_UPLOAD_DIR=/home/agent-admin/agent-app/upload_files
AGENT_KEY_PATH=/home/agent-admin/agent-app/api_keys/t_secret.key
AGENT_LOG_DIR=/var/log/agent-app
```

## 6.9 테스트용 API 키 파일 생성

원본 미션은 t_secret.key에 교육용 고정 문자열 agent_api_key_test 한 줄을 넣도록 요구합니다. 이 값은 실제 서비스용 비밀 키가 아니며 시험 자료에만 사용합니다.

### 실습 17 — 테스트 파일 생성 및 권한 지정

**agent-admin 셸:**

```bash
(
  set -e
  [ "$(hostname)" = codyssey-linux-lab ] && [ "$(whoami)" = agent-admin ]
  [ "$AGENT_KEY_PATH" = /home/agent-admin/agent-app/api_keys/t_secret.key ]
  [ "$(stat -c '%U:%G:%a' "$AGENT_HOME/api_keys")" = agent-admin:agent-core:2770 ]
  if [ -e "$AGENT_KEY_PATH" ] || [ -L "$AGENT_KEY_PATH" ]; then
    echo "[STOP] 기존 키 파일은 덮어쓰지 않습니다."
    exit 1
  fi
  umask 077
  set -o noclobber
  printf '%s\n' 'agent_api_key_test' > "$AGENT_KEY_PATH"
  chgrp agent-core "$AGENT_KEY_PATH"
  chmod 660 "$AGENT_KEY_PATH"
  stat -c '%a %U:%G %n' "$AGENT_KEY_PATH"
  if cmp -s "$AGENT_KEY_PATH" <(printf '%s\n' 'agent_api_key_test'); then
    echo "[OK] 미션 테스트 문자열과 정확히 일치"
  else
    echo "[STOP] 테스트 키 파일 내용 확인 필요"
    exit 1
  fi
)
```

| 명령/문법 | 설명 |
|---|---|
| printf '%s\n' | 지정 문자열 한 줄과 줄바꿈을 파일에 기록 |
| chgrp agent-core | 파일 그룹을 핵심 그룹으로 지정 |
| chmod 660 | 운영 소유자와 핵심 그룹 읽기·쓰기, 기타 사용자 권한 없음 |
| cmp -s | 두 파일 내용이 같은지 출력 없이 비교 |
| <(명령) | Bash 프로세스 치환. 명령의 출력 내용을 비교용 입력으로 제공 |

예상 출력: 660 agent-admin:agent-core와 테스트 문자열 일치 메시지. 키 파일 내용을 화면에 출력할 필요는 없습니다. 기존 키 파일이 있다면 변경 전에 실제 용도를 확인합니다.

### 실습 18 — 다른 사용자 권한 검증

**별도 macOS 터미널 B에서** orb -m codyssey-linux-lab 으로 접속합니다. 여기서는 기존 실습 진행자 권한으로 접속해야 합니다.

```bash
hostname
whoami
sudo -n -u agent-dev -- id
sudo -n -u agent-test -- id
```

```bash
(
  set -e
  [ "$(uname -s)" = Linux ] && [ "$(hostname)" = codyssey-linux-lab ] && [ "$(id -u)" != 0 ]
  sudo -n true
  KEY=/home/agent-admin/agent-app/api_keys/t_secret.key
  sudo -n test -f "$KEY"
  sudo -n -u agent-admin -- test -r "$KEY"
  sudo -n -u agent-admin -- test -w "$KEY"
  sudo -n -u agent-dev -- test -r "$KEY"
  sudo -n -u agent-dev -- test -w "$KEY"
  sudo -n -u agent-test -- id >/dev/null
  if sudo -n -u agent-test -- test -r "$KEY" || sudo -n -u agent-test -- test -w "$KEY"; then
    echo "[STOP] 테스트 사용자에게 키 접근 권한이 있습니다."
    exit 1
  fi
  echo "[OK] 운영·개발 계정만 읽기·쓰기 가능"
)
```

test -r / -w는 해당 사용자가 읽고 쓸 수 있는지 검사합니다. 파일의 실제 키 값은 표시하지 않습니다. sudo 실행 자체가 실패한 경우 접근 차단 성공으로 판단하면 안 됩니다.

## 6.10 일반 사용자 권한으로 앱 실행

### 실습 19 — 실행 전 자원과 포트 확인

**agent-admin 셸 A:**

```bash
whoami
id -u
source "$HOME/b4-1-agent.env"
test -r "$AGENT_KEY_PATH" && echo "[OK] 키 읽기 가능"
test -w "$AGENT_LOG_DIR" && echo "[OK] 로그 쓰기 가능"
ss -ltn '( sport = :15034 )'
```

ss -ltn은 TCP 연결 대기 포트를 숫자로 출력합니다. 헤더 외에 15034 포트가 표시되면 이미 다른 프로세스가 사용하고 있을 수 있습니다. 기존 프로세스를 kill하거나 임의 종료하지 말고 터미널 B에서 확인합니다.

```bash
sudo -n ss -ltnp '( sport = :15034 )'
```

위 sudo 명령은 실습 진행자 셸 B에서만 실행합니다.

### 실습 20 — 실제 제공 파일 선택

**agent-admin 셸 A:**

```bash
find "$AGENT_HOME/runtime" -type f -exec file -- {} +
```

교육기관 README에 지정된 진입 파일의 전체 경로를 확인한 다음 아래 블록에 입력합니다. 예시 파일명이 실제 ZIP에 없다면 그 이름을 사용하지 않습니다.

```bash
printf '제공 앱 진입 파일의 전체 경로: '
IFS= read -r APP_ENTRY
APP_ENTRY=$(realpath -e -- "$APP_ENTRY") && printf '선택 경로: %s\n' "$APP_ENTRY"
```

realpath -e는 존재하는 경로를 실제 절대경로로 바꿉니다. 경로가 없으면 오류가 발생합니다. APP_ENTRY는 현재 셸에만 저장됩니다.

다음 블록은 경로가 runtime 내부인지, 사용자 권한과 환경 변수가 맞는지 확인한 뒤 파일 유형을 출력합니다.

```bash
(
  set -e
  [ "$(hostname)" = codyssey-linux-lab ] && [ "$(whoami)" = agent-admin ] && [ "$(id -u)" != 0 ]
  [ "$AGENT_HOME" = /home/agent-admin/agent-app ] && [ "$AGENT_PORT" = 15034 ]
  case "$APP_ENTRY" in
    "$AGENT_HOME/runtime/"*) ;;
    *) echo "[STOP] 제공 앱 경로가 아닙니다."; exit 1 ;;
  esac
  test -f "$APP_ENTRY"
  file "$APP_ENTRY"
)
```

파일 설명과 uname -m을 비교합니다. x86-64 실행 파일은 x86_64 환경, ARM aarch64 실행 파일은 aarch64 환경을 사용합니다. 제공 자료의 설명이 다르면 실행하지 않습니다.

### 실습 21 — Python 소스인 경우

APP_ENTRY가 교육기관에서 지정한 Python 진입 파일이고 필요한 의존성이 준비된 경우에만 실행합니다.

```bash
(
  set -e
  [ "$(uname -s)" = Linux ] && [ "$(hostname)" = codyssey-linux-lab ] && [ "$(whoami)" = agent-admin ]
  [ "$(id -u)" != 0 ] && [ "$AGENT_PORT" = 15034 ]
  case "$APP_ENTRY" in
    "$AGENT_HOME/runtime/"*.py) ;;
    *) echo "[STOP] Python 진입 파일 경로를 확인하세요."; exit 1 ;;
  esac
  test -f "$APP_ENTRY"
  cd "$AGENT_HOME"
  python3 -u "$APP_ENTRY"
)
```

python3 -u는 출력 버퍼링을 줄여 시작 로그를 즉시 확인하는 데 도움이 됩니다. 제공 README에서 다른 작업 디렉터리나 가상환경 Python을 요구하면 그 지침을 사용합니다. 임의의 다른 Python 파일을 실행하지 않습니다.

### 실습 22 — Linux 실행 파일인 경우 (Python 실행과 택일)

교육기관이 제공한 실행 바이너리가 CPU 아키텍처와 맞고 신뢰할 수 있는 자료인 경우에만 실행합니다.

```bash
(
  set -e
  [ "$(uname -s)" = Linux ] && [ "$(hostname)" = codyssey-linux-lab ] && [ "$(whoami)" = agent-admin ]
  [ "$(id -u)" != 0 ] && [ "$AGENT_PORT" = 15034 ]
  case "$APP_ENTRY" in
    "$AGENT_HOME/runtime/"*) ;;
    *) echo "[STOP] 제공 앱 경로를 확인하세요."; exit 1 ;;
  esac
  test -f "$APP_ENTRY"
  FORMAT=$(file -b "$APP_ENTRY")
  case "$(uname -m):$FORMAT" in
    x86_64:*ELF*x86-64*|aarch64:*ELF*aarch64*) ;;
    *) echo "[STOP] ELF 파일 또는 CPU 아키텍처 불일치"; exit 1 ;;
  esac
  chmod u+x "$APP_ENTRY"
  cd "$AGENT_HOME"
  "$APP_ENTRY"
)
```

- file -b는 파일 이름을 제외한 형식 설명만 출력합니다.
- case는 CPU와 파일 형식 조합을 검사합니다.
- chmod u+x는 소유자 실행 권한만 추가합니다.
- "$APP_ENTRY"는 해당 제공 파일을 직접 실행합니다.

바이너리가 아니거나 형식 설명이 다르면 교육기관 제공 실행법을 확인합니다. Root로 실행하거나 미션과 무관한 앱으로 대체하지 않습니다.

앱이 정상 시작되면 터미널 A는 실행 중 상태로 유지됩니다. 다음 명령은 별도 터미널 B에서 진행합니다.

## 6.11 시작 점검(Boot Sequence) 5단계 확인

원본 미션의 시작 점검 예시는 다음 다섯 항목입니다. 실제 출력 문구는 제공 앱 버전에 따라 다를 수 있습니다.

| 순서 | 시작 점검 | 확인 의미 |
|---|---|---|
| 1/5 | Checking User Account | 일반 서비스 사용자로 실행 |
| 2/5 | Verifying Environment Variables | 환경 변수 값과 경로 확인 |
| 3/5 | Checking Required Files | 테스트 키 등 필수 파일 확인 |
| 4/5 | Checking Port Availability | 앱 포트 사용 가능 여부 확인 |
| 5/5 | Verifying Log Permission | 로그 폴더 쓰기 권한 확인 |

예상 출력 형식(원본의 참고 예시를 간략화):

```text
Starting Agent Boot Sequence...
[1/5] Checking User Account [OK]
[2/5] Verifying Environment Variables [OK]
[3/5] Checking Required Files [OK]
[4/5] Checking Port Availability [OK]
[5/5] Verifying Log Permission [OK]
All Boot Checks Passed!
Agent READY
```

### 실습 23 — 실패한 단계에 맞춰 원인 찾기

| 실패 단계 | 확인할 내용 |
|---|---|
| 사용자 | whoami, id -u (Root가 아닌지) |
| 환경 변수 | 환경 변수 파일을 source했는지 |
| 필수 파일 | 경로, 파일 존재 및 읽기 권한, 원본 테스트 문자열 |
| 포트 | ss -ltn으로 15034 충돌 여부 |
| 로그 권한 | agent-admin의 /var/log/agent-app 쓰기 및 통과 권한 |

실패한 상태에서 Agent READY를 수동 출력하거나 제공 앱의 검증 로직을 수정하지 않습니다. 원인을 해결하고 정상 실행 결과를 확인합니다.

## 6.12 Agent READY 확인

### 실습 24 — 실제 프로세스의 실행 사용자 확인

Agent READY는 제공 앱이 직접 출력해야 하는 준비 완료 메시지입니다. 해당 메시지가 나왔더라도 프로그램이 바로 종료되면 정상 운영 상태라고 볼 수 없습니다.

**실습 진행자 셸 B:**

```bash
hostname
sudo -n ss -ltnp '( sport = :15034 )'
ps -u agent-admin -o pid,ppid,comm
```

- ss의 -p는 포트를 사용하는 프로세스와 PID를 보여줍니다.
- ps -u는 지정 사용자의 프로세스를 조회합니다.
- -o pid,ppid,comm은 프로세스 번호, 부모 프로세스 번호, 명령 이름을 표시합니다.

ss 출력에서 앱의 pid= 뒤 숫자를 확인합니다. 그 번호를 아래 안내에 입력합니다.

```bash
printf '15034 포트를 사용하는 앱 PID(숫자): '
IFS= read -r APP_PID
case "$APP_PID" in
  ''|*[!0-9]*) echo "[STOP] 숫자 PID를 입력하세요." ;;
  *) ps -p "$APP_PID" -o pid,user,uid,comm; sudo -n readlink "/proc/$APP_PID/exe" ;;
esac
```

readlink는 해당 프로세스가 실제 사용 중인 실행 파일 경로를 확인합니다. Python 앱이면 Python 인터프리터 경로가 나올 수 있습니다. user=agent-admin 및 UID가 0이 아닌지 확인합니다. 관련 없는 프로세스를 앱으로 판정하지 않습니다.

제7장의 관제 대상은 실제 확인된 앱 파일명입니다. Python 파일일 경우 실제 진입 스크립트 경로, 바이너리일 경우 실제 실행 파일 경로를 개인 실습 기록에 보존합니다. 비밀이 들어 있을 수 있는 전체 프로세스 환경 변수나 명령 인수는 공개 레포에 올리지 않습니다.

## 6.13 TCP 15034 포트 실행 확인

### 실습 25 — 연결 대기 주소 확인

**실습 진행자 셸 B:**

```bash
sudo -n ss -4 -ltnp '( sport = :15034 )'
sudo -n ufw status verbose
```

- -4는 IPv4 연결만 표시합니다.
- -l은 LISTEN(연결 대기), -t는 TCP, -n은 숫자 주소, -p는 프로세스입니다.
- sport는 로컬 소켓의 포트를 선택하는 ss 필터입니다.

예상 결과(형식 예시):

```text
State   Recv-Q Send-Q Local Address:Port Peer Address:Port Process
LISTEN  0      5      0.0.0.0:15034      0.0.0.0:*       users:(("python3",pid=1234,fd=3))
```

실제 PID와 프로그램 이름은 다릅니다. Local Address:Port가 0.0.0.0:15034인지 확인하세요. 127.0.0.1:15034만 표시되면 해당 머신 내부 접속만 가능하므로 원본 요구조건과 다릅니다.

### 실습 26 — TCP 연결 시험

앱의 HTTP API 제공 여부를 확인하지 않았으므로 HTTP 경로를 임의로 요청하지 않고 TCP 연결 자체만 확인합니다.

Ubuntu 내부에서:

```bash
python3 -c 'import socket; s = socket.create_connection(("127.0.0.1", 15034), timeout=3); s.close(); print("[OK] TCP 15034 연결 성공")'
```

socket.create_connection은 지정 주소와 포트로 TCP 연결을 시도하고 timeout=3은 최대 연결 시간을 설정합니다. close는 연결을 닫습니다. 이는 앱 기능이나 인증 성공이 아닌 TCP 연결 가능성만 검증합니다.

Mac 또는 승인된 사설망 클라이언트에서 실제 Ubuntu 사설 IP로 확인할 수도 있습니다. macOS 터미널:

```bash
printf '실습 Ubuntu의 실제 사설 IPv4 주소: '
IFS= read -r LAB_IP
nc -vz -w 3 "$LAB_IP" 15034
```

nc(Netcat)는 TCP 연결을 시험하는 도구이며 -v는 상세 출력, -z는 데이터 전송 없이 연결 확인, -w 3은 시간 제한입니다. Mac에 nc가 없으면 해당 환경의 도구를 확인합니다. OrbStack 포트 전달 경로는 일반적인 방화벽 경로와 다를 수 있으므로 실제 방화벽 차단은 제3장의 비교 시험과 구분합니다.

### 실습 27 — 실행 환경 종합 확인

**실습 진행자 셸 B:**

```bash
(
  set -e
  [ "$(uname -s)" = Linux ] && [ "$(hostname)" = codyssey-linux-lab ] && [ "$(id -u)" != 0 ]
  sudo -n true
  sudo -n -u agent-admin -H -- bash --noprofile --norc -c '
    set -e
    source "$HOME/b4-1-agent.env"
    [ "$(id -u)" != 0 ]
    [ "$AGENT_HOME" = /home/agent-admin/agent-app ]
    [ "$AGENT_PORT" = 15034 ]
    [ "$AGENT_UPLOAD_DIR" = "$AGENT_HOME/upload_files" ]
    [ "$AGENT_KEY_PATH" = "$AGENT_HOME/api_keys/t_secret.key" ]
    [ "$AGENT_LOG_DIR" = /var/log/agent-app ]
    test -r "$AGENT_KEY_PATH"
    cmp -s "$AGENT_KEY_PATH" <(printf "%s\n" agent_api_key_test)
    test -w "$AGENT_UPLOAD_DIR"
    test -w "$AGENT_LOG_DIR"
    echo "[OK] 운영 계정 및 환경 변수 확인"
  '
  sudo -n ss -4 -H -ltn '( sport = :15034 )' |
    awk '$4 == "0.0.0.0:15034" {found=1} END {exit !found}'
  echo "[OK] IPv4 전체 인터페이스 15034 LISTEN"
  sudo -n ss -4 -ltnp '( sport = :15034 )'
  echo "[확인 필요] 실제 앱 PID/소유자, Boot Sequence 5단계 및 Agent READY는 화면과 대조하세요."
)
```

이 종합 블록은 경로·환경 변수·테스트 키·포트를 확인합니다. 실제 앱인지와 시작 점검 메시지는 별도 실습 결과와 대조해야 합니다. 특정 포트의 LISTEN만으로 앱이 정상이라고 판정하지 않습니다.

### 실습 28 — 정상 종료와 재실행 방법

앱 종료는 터미널 A에서 Ctrl+C입니다. 실행 중인 제공 앱이 종료된 뒤 터미널 B에서 다음을 확인합니다.

```bash
ss -ltn '( sport = :15034 )'
```

헤더 외에 연결 대기 행이 없어야 합니다. 다른 서비스가 같은 포트를 사용하고 있다면 임의 종료하지 말고 확인합니다.

다음 장에서 앱을 다시 실행할 때는 agent-admin 셸에 들어가 source "$HOME/b4-1-agent.env"를 실행하고, 실습 20에서 실제 진입 파일을 다시 선택한 뒤 21 또는 22 중 맞는 방식을 수행합니다. 앱을 켜 둔 상태로 제7장 관제 시험을 수행할 수도 있습니다. 중복 실행은 피합니다.

### 문제 해결

| 증상 | 해결 방법 |
|---|---|
| ZIP이 없음 | 교육기관 원본을 확보하고 제2장 파일 복사 절차 확인 |
| ZIP 검사 중 STOP | 경로, 링크, 중복 항목, 크기 제한 또는 압축 오류 확인. 검사를 우회하지 않음 |
| Permission denied | 현재 사용자와 제5장 상위 경로 권한·ACL 확인 |
| Exec format error | Linux 및 CPU 아키텍처 일치 여부 확인 |
| ModuleNotFoundError | 제공 README와 의존성 목록 확인, 승인된 가상환경 사용 |
| Address already in use | ss -ltnp로 포트 점유 프로세스 확인. 기존 프로세스 강제 종료 금지 |
| 환경 변수가 비어 있음 | 본인의 b4-1-agent.env를 source했는지 확인 |
| 키 검사 실패 | 정확한 경로, 접근 권한, 테스트 문자열 한 줄 여부 확인 |
| 로그 폴더 쓰기 오류 | agent-core 그룹과 디렉터리 권한을 제5장 기준으로 확인 |
| Agent READY가 없거나 바로 종료됨 | 실제 오류 로그와 시작 점검 단계 확인 |
| 15034 LISTEN인데 외부 연결 실패 | 주소, 사설망 경로, 방화벽 확인. 인터넷 공개로 해결하지 않음 |

### 제6장 마무리

이번 장의 실습 목표는 제공 앱을 agent-admin으로 실행하고 시작 점검 5단계 [OK], Agent READY, 0.0.0.0:15034 LISTEN을 실제로 확인하는 것입니다. 이 교재 자체는 앱 실행 성공을 증명하지 않습니다. 제공 ZIP과 실제 Ubuntu 환경에서 시험한 결과를 기록해야 합니다.

다음 제7장에서는 실제 확인된 프로세스와 포트를 기반으로 Bash 관제 스크립트 monitor.sh를 개발합니다. 기존 디렉터리 권한 및 환경 변수 구성을 유지합니다.

[전체 따라하기 목차로 돌아가기](../README.md)
