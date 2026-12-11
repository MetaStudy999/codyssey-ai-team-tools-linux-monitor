# 제7장. 시스템 관제 스크립트 개발

> 미션 B4-1 — Linux Monitor(리눅스 시스템 관제 및 자동화)
>
> 대상: Bash와 시스템 관제를 처음 배우는 입문자
>
> 목표: 실제 제공 앱의 프로세스·TCP 포트를 확인하고 CPU·메모리·루트 디스크의 사용률을 측정하며, 방화벽 상태와 임계값 초과를 경고하는 monitor.sh를 구현한다.

[전체 목차](../README.md) | [이전 장: 제6장 애플리케이션 실행 환경 구축](CH06-APPLICATION-RUNTIME.md) | [관제 스크립트 원본](../scripts/monitor.sh)

## 시작하기 전에

- 제2~6장까지 수행한 미션 전용 Ubuntu(codyssey-linux-lab)를 사용합니다.
- 기존 MCP 서버, 터널, Codex 운영 머신에서 실행하거나 설정을 바꾸지 않습니다.
- 제공 앱은 실제 agent-app-linux-x86 또는 agent-app-linux-arm64입니다. 제공 ZIP의 SHA-256과 두 파일의 ELF 형식을 재확인했습니다. Python 소스 파일은 없으므로 agent_app.py라는 이름을 임의로 찾지 않습니다.
- 앱은 제6장 방식으로 agent-admin 계정에서 실행합니다. 앱 자체에 CPU·메모리 부하를 발생시키는 코드가 포함되어 있으므로 별도 실습 머신에서 자원 부족을 주의합니다.
- 스크립트는 Bash만 사용합니다. 제7장은 점검과 콘솔 출력까지의 구현이며, 제8장에서 monitor.log 누적 기록 및 최대 10MB/10개 파일 관리 기능을 이어서 구현합니다. 제9장에서 Cron을 등록합니다.
- 이 장에서 관리자 권한은 스크립트 배치·권한 설정 및 별도 승인된 방화벽 상태 조회 정책에만 사용합니다. monitor.sh는 Root로 실행하지 않습니다.
- 명령 블록만 복사합니다. 예상 출력이나 설명 문장을 터미널에 입력하지 않습니다.

### 실행 창 구분

| 창 | 사용자 | 역할 |
|---|---|---|
| A | agent-admin | 제6장의 제공 앱 실행, Ctrl+C로 정상 종료 |
| B | 기존 실습 진행자 | 파일 배치 및 점검 명령 실행, sudo -u로 역할별 시험 |
| C(필요 시) | agent-dev | Bash 문법과 관제 코드 학습 |

macOS에서 필요한 창마다 `orb -m codyssey-linux-lab`으로 명시적으로 접속합니다. 독립 VM이라면 해당 VM의 직접 콘솔을 사용합니다.

## 장별 세부 목차

- [7.1 Bash 셸 스크립트 기본 문법](#71-bash-셸-스크립트-기본-문법)
- [7.2 monitor.sh 파일 생성](#72-monitorsh-파일-생성)
- [7.3 프로세스 상태 점검 기능 구현](#73-프로세스-상태-점검-기능-구현)
- [7.4 포트 상태 점검 기능 구현](#74-포트-상태-점검-기능-구현)
- [7.5 방화벽 상태 점검 기능 구현](#75-방화벽-상태-점검-기능-구현)
- [7.6 CPU 사용률 수집 기능 구현](#76-cpu-사용률-수집-기능-구현)
- [7.7 메모리 사용률 수집 기능 구현](#77-메모리-사용률-수집-기능-구현)
- [7.8 디스크 사용률 수집 기능 구현](#78-디스크-사용률-수집-기능-구현)
- [7.9 임계값 경고 기능 구현](#79-임계값-경고-기능-구현)
- [7.10 종료 코드 및 예외 처리 구현](#710-종료-코드-및-예외-처리-구현)
- [7.11 스크립트 소유자 및 그룹 설정](#711-스크립트-소유자-및-그룹-설정)
- [7.12 스크립트 실행 권한 750 설정](#712-스크립트-실행-권한-750-설정)
- [7.13 관제 스크립트 실행 확인](#713-관제-스크립트-실행-확인)

## 7.1 Bash 셸 스크립트 기본 문법

### 시스템 관제의 흐름

```mermaid
flowchart TD
    S["monitor.sh 시작"] --> P{"실제 앱 프로세스 존재?"}
    P -->|아니오| F["ERROR / exit 1"]
    P -->|예| L{"앱 PID가 TCP 15034 LISTEN?"}
    L -->|아니오| F
    L -->|예| U{"UFW 상태"}
    U -->|active| M["CPU·메모리·디스크 측정"]
    U -->|inactive 또는 unknown| W["경고 출력 후 계속"]
    W --> M
    M -->|측정 실패| E["ERROR / exit 2"]
    M -->|측정 성공| T{"임계값 초과?"}
    T -->|예| A["WARNING 출력"]
    T -->|아니오| R["프로세스와 포트 다시 확인"]
    A --> R
    R -->|실패| F
    R -->|정상| O["시간·PID·자원 사용률 콘솔 출력 / exit 0"]
    O -. "제8장에서 추가" .-> LOG["monitor.log 누적 및 순환 관리"]
```

셸(Shell)은 명령어를 해석하고 실행하는 프로그램입니다. Bash는 셸의 한 종류입니다. 스크립트는 이러한 명령을 파일로 저장하여 반복 실행하는 방법입니다.

### 실습 1 — 작업 환경 확인

Ubuntu 터미널 B:

```bash
hostname
whoami
id
uname -m
bash --version | head -n 1
```

hostname은 현재 머신 이름, whoami는 사용자 이름, id는 사용자·그룹 번호, uname -m은 CPU 구조, bash --version은 Bash 버전을 표시합니다. 파이프 기호(|)는 앞 명령의 출력을 다음 명령으로 전달합니다.

### 실습 2 — 변수, 조건문과 함수 연습

아래 블록은 파일을 만들거나 시스템을 변경하지 않습니다.

```bash
(
  CPU=25
  LIMIT=20
  printf 'CPU=%s%%, LIMIT=%s%%\n' "$CPU" "$LIMIT"

  if [ "$CPU" -gt "$LIMIT" ]; then
    echo "[WARNING] CPU 기준 초과"
  else
    echo "[OK] CPU 기준 이하"
  fi

  show_value() {
    local name="$1" value="$2"
    printf '%s=%s\n' "$name" "$value"
  }

  show_value MEM 8
)
```

| 문법 | 의미 |
|---|---|
| ( ... ) | 별도의 셸 환경에서 실행하여 변수 등이 현재 셸에 남지 않도록 합니다. |
| CPU=25 | CPU라는 변수에 숫자 25를 저장합니다. 등호 앞뒤에 공백을 넣지 않습니다. |
| "$CPU" | 변수 값을 하나의 인수로 전달합니다. |
| printf | 형식을 지정하여 출력합니다. %s는 문자열, %%는 % 문자, \n은 줄바꿈입니다. |
| if / then / else / fi | 조건에 따라 서로 다른 명령을 실행합니다. |
| -gt | Greater Than, 정수가 기준보다 큰지 비교합니다. |
| show_value() | 재사용할 함수를 정의합니다. |
| local | 함수 안에서만 사용하는 변수입니다. |
| $1 / $2 | 함수에 전달된 첫 번째와 두 번째 인수입니다. |

예상 출력:

```text
CPU=25%, LIMIT=20%
[WARNING] CPU 기준 초과
MEM=8
```

CPU를 20으로 바꾸면 초과 조건이 아니므로 [OK]가 나와야 합니다. 실제 스크립트의 CPU·메모리 값은 소수점이 포함되므로 정수 비교 대신 awk를 사용합니다.

## 7.2 monitor.sh 파일 생성

최종 저장 경로는 원본 미션대로 /home/agent-admin/agent-app/bin/monitor.sh입니다. GitHub에서는 학습용 소스코드를 scripts/monitor.sh에 보관합니다.

제7장 버전은 실제 로그 파일에 쓰지 않고 제8장에서 그대로 사용할 로그 형식 한 줄을 화면에 표시합니다. 이를 구분하면 프로세스·포트·자원 측정부터 단계별로 문제를 찾을 수 있습니다.

### 실습 3 — GitHub의 제7장 소스 내려받기

Ubuntu 터미널 B의 실습 진행자 계정에서 실행합니다. 아래는 현재 로컬 저장소의 작업 파일을 덮어쓰지 않고, GitHub에 기록된 제7장 스크립트 버전만 가져오는 방법입니다.

```bash
(
  set -e
  set -o pipefail
  [ "$(uname -s)" = Linux ] && [ "$(hostname)" = codyssey-linux-lab ] || exit 1
  REPO="$HOME/workspaces/codyssey-ai-team-tools-linux-monitor"
  SOURCE="$HOME/monitor-ch07.sh"
  git -C "$REPO" remote get-url origin
  case "$(git -C "$REPO" remote get-url origin)" in
    https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor.git|https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor|git@github.com:MetaStudy999/codyssey-ai-team-tools-linux-monitor.git) ;;
    *) echo "[STOP] 저장소 주소 확인"; exit 1 ;;
  esac
  if [ -e "$SOURCE" ] || [ -L "$SOURCE" ]; then
    echo "[STOP] 기존 실습 파일을 보존합니다: $SOURCE"
    exit 1
  fi
  GIT_TERMINAL_PROMPT=0 git -C "$REPO" fetch origin main
  umask 077
  set -o noclobber
  git -C "$REPO" show 163c168e80c708a0f5ed1da806000174548e33f5:scripts/monitor.sh > "$SOURCE"
  bash -n "$SOURCE"
  [ "$(git hash-object "$SOURCE")" = b35cb8e96933235e2aa306c933a68b6dd917dbce ]
  printf '[OK] 제7장 원본 저장: %s\n' "$SOURCE"
)
```

| 명령 | 설명 |
|---|---|
| git -C 경로 | 지정한 저장소에서 Git 명령 실행 |
| remote get-url origin | 원격 저장소 주소 확인 |
| git fetch origin main | 원격 이력과 객체를 가져옴. 현재 작업 파일이나 브랜치를 변경하지 않음 |
| git show 커밋:경로 | 지정한 커밋의 파일 내용 읽기 |
| umask 077 | 새 파일을 현재 사용자 중심으로 제한 |
| set -o noclobber | 이미 있는 파일을 일반 리다이렉션으로 덮어쓰지 않음 |
| bash -n | 스크립트를 실행하지 않고 문법 검사 |
| git hash-object | 파일의 Git 객체 식별값 확인 |

제8장에서 소스가 수정되더라도 위 커밋은 제7장 버전을 가리킵니다. 기존 SOURCE가 있다면 삭제하거나 덮어쓰지 말고 동일한 파일인지 확인하세요.

### 실습 4 — 전체 소스코드 읽기 및 직접 작성

다음 코드가 제7장의 전체 Bash 구현입니다. 위 실습 3으로 이미 저장했다면 다시 입력할 필요는 없습니다. 직접 작성하려면 nano "$HOME/monitor-ch07.sh"를 실행하되 기존 파일이 없는 경우에만 아래 전체 코드를 붙여넣고 Ctrl+O → Enter → Ctrl+X로 저장합니다. 이후 bash -n으로 문법을 확인합니다.

```bash
#!/bin/bash
# B4-1 Chapter 7: health checks, resource sampling and console warnings.
# Chapter 8 adds persistent logging and rotation.
set -u
set -o pipefail
export LC_ALL=C
export PATH=/usr/sbin:/usr/bin:/sbin:/bin

AGENT_HOME=/home/agent-admin/agent-app
AGENT_PORT=15034
CPU_LIMIT=20
MEM_LIMIT=10
DISK_LIMIT=80

fail_health() { printf '[ERROR] %s\n' "$*" >&2; return 1; }
fail_measure() { printf '[ERROR] %s\n' "$*" >&2; return 2; }

app_path() {
  case "$(uname -m)" in
    x86_64) printf '%s\n' "$AGENT_HOME/runtime/agent-app-linux-x86" ;;
    aarch64|arm64) printf '%s\n' "$AGENT_HOME/runtime/agent-app-linux-arm64" ;;
    *) return 1 ;;
  esac
}

find_app_pids() {
  local expected="$1" pid exe pids
  pids=$(ps -u agent-admin -o pid=) || return 1
  while read -r pid; do
    [[ "$pid" =~ ^[0-9]+$ ]] || continue
    exe=$(readlink "/proc/$pid/exe" 2>/dev/null) || continue
    [[ "$exe" == "$expected" ]] && printf '%s\n' "$pid"
  done <<< "$pids"
  return 0
}

find_listener_pid() {
  local lines="$1" candidates="$2" pid
  # Match exact IPv4 wildcard listener and its actual owner PID.
  while read -r pid; do
    [[ "$pid" =~ ^[0-9]+$ ]] || continue
    if awk -v pid="$pid" -v port="$AGENT_PORT" '
      $4 == "0.0.0.0:" port && $0 ~ ("pid=" pid ",") { found=1 }
      END { exit !found }
    ' <<< "$lines"; then
      printf '%s\n' "$pid"
      return 0
    fi
  done <<< "$candidates"
  return 1
}

firewall_state() {
  local output
  # Optional exact read-only sudo permission; never activate/change UFW here.
  output=$(sudo -n -- /usr/sbin/ufw status 2>/dev/null) || {
    printf 'UNKNOWN\n'
    return 0
  }
  if grep -qx 'Status: active' <<< "$output"; then
    printf 'ACTIVE\n'
  elif grep -qx 'Status: inactive' <<< "$output"; then
    printf 'INACTIVE\n'
  else
    printf 'UNKNOWN\n'
  fi
}

cpu_sample() {
  # user nice system idle iowait irq softirq steal; guest fields already counted.
  awk '$1=="cpu" && NF>=9 {
    total=0
    for(i=2;i<=9;i++) total+=$i
    printf "%.0f %.0f\n", total, $5+$6
    found=1; exit
  } END { if (!found) exit 1 }' /proc/stat
}

cpu_percent() {
  local t1 i1 t2 i2
  read -r t1 i1 < <(cpu_sample)
  [[ "${t1:-}" =~ ^[0-9]+$ && "${i1:-}" =~ ^[0-9]+$ ]] || return 1
  sleep 1 || return 1
  read -r t2 i2 < <(cpu_sample)
  [[ "${t2:-}" =~ ^[0-9]+$ && "${i2:-}" =~ ^[0-9]+$ ]] || return 1
  awk -v a="$t1" -v b="$i1" -v c="$t2" -v d="$i2" 'BEGIN {
    dt=c-a; di=d-b
    if(dt<=0 || di<0 || di>dt) exit 1
    printf "%.2f\n", 100*(dt-di)/dt
  }'
}

mem_percent() {
  awk '
    $1=="MemTotal:" {total=$2; got_total=1}
    $1=="MemAvailable:" {available=$2; got_available=1}
    END {
      if(!got_total || !got_available || total<=0 || available<0 || available>total) exit 1
      printf "%.2f\n", 100*(total-available)/total
    }
  ' /proc/meminfo
}

disk_percent() {
  df -P / | awk 'NR==2 && $5 ~ /^[0-9]+%$/ {
    sub(/%$/, "", $5); print $5; found=1
  } END { if (!found) exit 1 }'
}

warn_if_over() {
  local label="$1" value="$2" limit="$3"
  if awk -v v="$value" -v l="$limit" 'BEGIN {exit !(v>l)}'; then
    printf '[WARNING] %s %s%% > %s%%\n' "$label" "$value" "$limit"
  fi
  return 0
}

main() {
  local expected candidates listeners pid fw cpu mem disk timestamp
  if [[ "$(uname -s)" != Linux || "$(hostname)" != codyssey-linux-lab ||
        "$(id -u)" == 0 || "$(id -un)" != agent-admin ]]; then
    fail_measure "Run only on codyssey-linux-lab as agent-admin"; return 2
  fi
  local cmd
  for cmd in ps readlink ss awk grep df date sleep sudo; do
    command -v "$cmd" >/dev/null || { fail_measure "Missing command: $cmd"; return 2; }
  done

  expected=$(app_path) || { fail_measure "Unsupported CPU architecture"; return 2; }
  candidates=$(find_app_pids "$expected") || { fail_health "Cannot inspect app processes"; return 1; }
  [[ -n "$candidates" ]] || { fail_health "Agent app process not found: $expected"; return 1; }
  printf '[OK] Agent process found\n'

  listeners=$(ss -4 -H -ltnp '( sport = :15034 )') || { fail_health "Cannot inspect TCP port"; return 1; }
  pid=$(find_listener_pid "$listeners" "$candidates") ||
    { fail_health "Agent does not own 0.0.0.0:15034 LISTEN"; return 1; }
  printf '[OK] Agent LISTEN port %s (PID:%s)\n' "$AGENT_PORT" "$pid"

  fw=$(firewall_state)
  case "$fw" in
    ACTIVE) printf '[OK] UFW active\n' ;;
    INACTIVE) printf '[WARNING] UFW inactive\n' ;;
    *) printf '[WARNING] UFW status unknown; check read-only permission or backend\n' ;;
  esac

  cpu=$(cpu_percent) || { fail_measure "CPU measurement failed"; return 2; }
  mem=$(mem_percent) || { fail_measure "Memory measurement failed"; return 2; }
  disk=$(disk_percent) || { fail_measure "Disk measurement failed"; return 2; }
  printf 'CPU: %s%%\nMEM: %s%%\nDISK_USED: %s%%\n' "$cpu" "$mem" "$disk"
  warn_if_over CPU "$cpu" "$CPU_LIMIT"
  warn_if_over MEM "$mem" "$MEM_LIMIT"
  warn_if_over DISK_USED "$disk" "$DISK_LIMIT"

  # Recheck the socket after sampling, in case the app exited meanwhile.
  candidates=$(find_app_pids "$expected") || { fail_health "Process recheck failed"; return 1; }
  listeners=$(ss -4 -H -ltnp '( sport = :15034 )') || { fail_health "Port recheck failed"; return 1; }
  pid=$(find_listener_pid "$listeners" "$candidates") || { fail_health "Agent stopped during sampling"; return 1; }

  timestamp=$(date '+%Y-%m-%d %H:%M:%S') || { fail_measure "Timestamp failed"; return 2; }
  printf '[%s] PID:%s CPU:%s%% MEM:%s%% DISK_USED:%s%%\n' "$timestamp" "$pid" "$cpu" "$mem" "$disk"
  return 0
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
  main "$@"
fi
```

코드 첫 줄 #!/bin/bash는 실행할 인터프리터를 지정하는 Shebang(실행기 지정)입니다. set -u는 정의되지 않은 변수 사용을 오류로 처리하고, set -o pipefail은 파이프의 앞쪽 명령 실패도 확인하도록 합니다. LC_ALL=C와 고정 PATH는 명령 출력 형식과 실행 경로의 일관성을 높입니다. 마지막 BASH_SOURCE 검사는 파일을 직접 실행한 경우에만 main 함수를 호출하도록 합니다. source로 불러오면 함수를 개별 시험할 수 있습니다.

## 7.3 프로세스 상태 점검 기능 구현

### 실습 5 — 실제 제공 앱 실행 경로 확인

터미널 A에서 제6장 실습 21의 제공 앱을 실행합니다. 시작 점검이 끝날 때까지 해당 창을 유지합니다. 터미널 B:

```bash
sudo -n -u agent-admin -H -- ps -u agent-admin -o pid,ppid,comm
sudo -n ss -4 -ltnp '( sport = :15034 )'
```

ps는 프로세스 조회 명령입니다. -u agent-admin은 지정 사용자의 프로세스를 대상으로 하고 -o는 출력 항목을 선택합니다. PID는 프로세스 번호, PPID는 부모 프로세스 번호, comm은 명령 이름입니다.

실제 제공 앱은 PyInstaller(파이썬 프로그램 패키징 도구)로 만들어진 실행 파일입니다. 프로세스가 둘 이상 나타날 수 있고 comm 이름이 길이 제한으로 잘릴 수도 있습니다. 단순 pgrep 문자열 일치만으로 포트를 소유한 프로세스를 확정하지 않습니다.

### 실습 6 — 실제 실행 파일 경로 확인

터미널 B에서 ss 결과의 pid= 숫자를 확인한 뒤 아래를 실행합니다.

```bash
printf '15034를 보유한 실제 PID(숫자): '
IFS= read -r APP_PID
case "$APP_PID" in
  ''|*[!0-9]*) echo "[STOP] 숫자 PID를 입력하세요." ;;
  *)
    ps -p "$APP_PID" -o pid,user,uid,comm
    sudo -n -u agent-admin -- readlink "/proc/$APP_PID/exe"
    ;;
esac
```

readlink는 실행 중인 프로세스의 실제 실행 파일을 확인합니다. /proc는 커널이 실행 중인 시스템 정보를 제공하는 가상 파일시스템입니다.

예상 경로:

```text
/home/agent-admin/agent-app/runtime/agent-app-linux-x86
```

ARM64에서는 끝 파일명만 agent-app-linux-arm64입니다. find_app_pids 함수는 agent-admin의 프로세스 목록을 읽고 /proc/PID/exe가 정확히 기대 경로와 같은 PID만 후보로 수집합니다. 파일 이름이 비슷한 다른 앱이나 PID만 같은 문자열은 정상으로 처리하지 않습니다. 프로세스가 없거나 접근 제한으로 식별할 수 없으면 종료 코드 1을 반환합니다.

## 7.4 포트 상태 점검 기능 구현

### 실습 7 — 실제 포트 연결 대기 상태 확인

```bash
sudo -n -u agent-admin -H -- ss -4 -H -ltnp '( sport = :15034 )'
```

| 옵션 | 설명 |
|---|---|
| -4 | IPv4 소켓만 표시 |
| -H | 제목 행을 제외 |
| -l | LISTEN(연결 대기) 상태 |
| -t | TCP 통신 |
| -n | 주소와 포트를 숫자로 표시 |
| -p | 소켓을 보유한 프로세스 정보 |
| sport = :15034 | 로컬 소켓의 포트를 선택하는 필터 |

예상 출력 형식:

```text
LISTEN 0 5 0.0.0.0:15034 0.0.0.0:* users:(("agent-app-linux",pid=1234,fd=3))
```

실제 PID는 달라집니다. 포트만 정상인 다른 앱을 오인하지 않기 위해 find_listener_pid 함수는 Local Address가 정확히 0.0.0.0:15034이고, 소켓 소유 PID가 앞에서 확인한 실제 앱의 PID인지 동시에 검사합니다. PID 12를 PID 123으로 오인하지 않도록 뒤의 쉼표까지 비교합니다.

0.0.0.0은 모든 IPv4 인터페이스에서 연결을 기다린다는 뜻이며 127.0.0.1과 다릅니다. 이 검사는 연결 대기와 프로세스 소유 관계를 확인하며 전체 애플리케이션 기능 또는 외부 접근을 보장하는 것은 아닙니다.

소켓 소유 정보가 권한이나 환경 문제로 나오지 않으면 실패를 정상으로 바꾸지 않습니다. 같은 agent-admin 계정으로 확인하고 OrbStack의 /proc 및 소켓 조회 지원 여부를 점검합니다.

## 7.5 방화벽 상태 점검 기능 구현

### 실습 8 — 관리자와 일반 사용자의 조회 차이

UFW(Uncomplicated Firewall)는 Ubuntu의 방화벽 관리 도구입니다. 실제 방화벽 상태는 ufw status로 확인합니다.

터미널 B:

```bash
sudo -n /usr/sbin/ufw status
sudo -n -u agent-admin -H -- sudo -n -- /usr/sbin/ufw status
```

첫 줄은 기존 실습 진행자의 권한으로 상태를 조회합니다. 두 번째 줄은 운영 계정의 제한된 권한에서 같은 조회를 시도합니다. 제4장에서는 운영 계정에 일반 sudo 관리자 권한을 부여하지 않았으므로 두 번째 줄이 실패할 수 있습니다.

| 결과 | 스크립트 처리 |
|---|---|
| Status: active | OK |
| Status: inactive | WARNING을 표시하고 측정 계속 |
| 권한 부족, UFW 오류, 해석할 수 없는 출력 | UNKNOWN 경고를 표시하고 측정 계속 |

systemctl is-active ufw나 설정 파일 한 줄만으로 실제 방화벽 규칙이 정상 적용됐다고 단정하지 않습니다. UFW 활성 여부와 실제 외부 패킷 차단 여부도 별개이므로 제3장 비교 시험을 유지합니다.

### 실습 9 — 조회 권한의 최소 범위 설정(필요한 경우, 별도 승인 후)

실제 UFW 상태를 agent-admin이 매분 확인하려면 권한 문제가 해결되어야 합니다. 일반 sudo 권한을 주는 대신 **딱 한 명령 /usr/sbin/ufw status만 암호 없이 실행할 수 있게 하는 방식**을 교재에서 선택했습니다. 이는 원본 미션에 명시된 sudoers 구성 방식이 아니라 최소 권한을 지키기 위한 구현 선택입니다.

학교·실습 환경의 관리자 승인 없이 sudoers를 변경하지 않습니다. 승인할 수 없는 환경이라면 이 단계는 수행하지 않고 UNKNOWN을 미해결 상태로 기록합니다. 다른 머신에서 시도하거나 권한을 우회하지 않습니다.

승인된 전용 머신의 터미널 B에서 아래를 실행합니다. 기존 파일이 있으면 중단합니다.

```bash
(
  set -e
  [ "$(uname -s)" = Linux ] && [ "$(hostname)" = codyssey-linux-lab ] && [ "$(id -u)" != 0 ] || exit 1
  sudo -n true
  sudo -n test -x /usr/sbin/ufw
  sudo -n visudo -c
  TARGET=/etc/sudoers.d/b4-1-ufw-status
  if sudo -n test -e "$TARGET" || sudo -n test -L "$TARGET"; then
    echo "[STOP] 기존 권한 설정 보존"
    exit 1
  fi
  TMP=$(mktemp)
  trap 'rm -f -- "$TMP"' EXIT
  printf '%s\n' 'agent-admin ALL=(root) NOPASSWD: /usr/sbin/ufw status' > "$TMP"
  sudo -n visudo -cf "$TMP"
  sudo -n install -o root -g root -m 0440 "$TMP" "$TARGET"
  if ! sudo -n visudo -c; then
    echo "[STOP] 전체 sudoers 검사 실패. 방금 생성한 파일만 복구해야 합니다."
    exit 1
  fi
  sudo -n -l -U agent-admin
  sudo -n -u agent-admin -H -- sudo -n -- /usr/sbin/ufw status
)
```

| 명령/옵션 | 설명 |
|---|---|
| visudo -c | 전체 sudoers 문법 확인 |
| visudo -cf 파일 | 지정 파일의 문법 확인 |
| agent-admin ALL=(root) | 운영 계정이 지정된 Root 명령만 실행하도록 정의 |
| NOPASSWD | 아래의 정확한 한 명령만 암호 입력 없이 허용 |
| /usr/sbin/ufw status | 실행 파일 절대경로와 인수 status를 함께 지정 |
| install -o root -g root -m 0440 | 관리자 소유의 읽기 전용 권한 설정 파일 설치 |
| sudo -l -U agent-admin | 등록된 운영 계정 권한을 조회(명령 실행 아님) |

Ubuntu 기본 sudoers의 /etc/sudoers.d 포함 설정이 실제로 활성화되어 있어야 합니다. 전체 설정 검사 및 제한된 조회 성공을 확인합니다. ufw enable, disable, reset 등의 권한 또는 ALL 명령 권한은 부여하지 않습니다. 예상 외 관리자 권한이 보이면 중단합니다.

복구가 필요한 경우 직접 콘솔의 승인된 기존 관리자 계정으로 이번 실습에서 생성한 파일만 확인 후 제거하고 visudo -c로 재검증합니다. 기존 /etc/sudoers 전체를 수정하거나 다른 파일을 삭제하지 않습니다. sudo 자체가 사용할 수 없으면 VM 관리자의 복구 콘솔을 이용합니다.

## 7.6 CPU 사용률 수집 기능 구현

CPU(Central Processing Unit, 중앙처리장치)는 프로그램의 명령을 처리합니다. 전체 CPU 사용률은 일정 시간 동안 CPU가 사용된 비율입니다. 프로세스 한 개의 %CPU나 uptime의 평균 부하와 다릅니다.

### 실습 10 — Linux CPU 누적 시간 확인

```bash
head -n 1 /proc/stat
sleep 1
head -n 1 /proc/stat
```

head -n 1은 파일의 첫 줄을 읽습니다. sleep 1은 1초간 대기합니다. 두 결과가 다르게 출력되는 것이 일반적입니다.

cpu 행의 처음 8개 숫자는 user, nice, system, idle, iowait, irq, softirq, steal 순서입니다. guest 및 guest_nice는 앞 항목에 이미 포함된 시간이므로 합계에 다시 넣지 않습니다.

### 실습 11 — 두 측정값의 차이로 사용률 계산

이 교재에서는 idle+iowait를 비사용 시간으로 분류합니다. iowait는 완벽한 측정값이 아니며 감소하거나 환경별로 다르게 집계될 수 있습니다. 잘못된 차이가 나오면 스크립트는 오류를 반환합니다.

```text
총시간 변화 = 두 번째 총시간 - 첫 번째 총시간
비사용시간 변화 = 두 번째 idle+iowait - 첫 번째 idle+iowait
CPU 사용률(%) = (총시간 변화 - 비사용시간 변화) / 총시간 변화 × 100
```

연습: 첫 측정 총시간 1000, 비사용시간 700, 두 번째 총시간 1100, 비사용시간 775라면 사용률은 (100-75)/100×100=25%입니다.

```bash
awk 'BEGIN {total=1100-1000; idle=775-700; printf "CPU: %.2f%%\n", 100*(total-idle)/total}'
```

awk는 텍스트를 읽고 계산하는 도구입니다. BEGIN은 입력 파일을 읽기 전에 실행하는 코드이며 %.2f는 소수점 둘째 자리까지 표시합니다.

예상 출력: CPU: 25.00%.

실제 monitor.sh의 cpu_sample은 /proc/stat의 합계와 비사용 시간을 가져오고 cpu_percent는 1초 간격의 두 값을 비교합니다. OrbStack이나 VM에서는 커널이 보고하는 가상환경/공유 자원 통계를 읽으므로 물리 iMac의 전체 사용률과 같다고 가정하지 않습니다.

## 7.7 메모리 사용률 수집 기능 구현

RAM(Random Access Memory, 주기억장치)은 프로그램 실행 중 필요한 데이터를 보관합니다. Linux는 남는 RAM을 파일 캐시에도 사용하므로 MemFree만 빼서 사용량을 계산하면 오해가 생길 수 있습니다.

### 실습 12 — 메모리 정보 확인

```bash
free -h
grep -E '^(MemTotal|MemAvailable):' /proc/meminfo
```

- free -h: 메모리 상태를 읽기 쉬운 단위로 표시합니다.
- grep -E: 정규식에 일치하는 행을 찾습니다. ^는 줄 시작, |는 또는 조건입니다.
- MemTotal: 전체 메모리.
- MemAvailable: 새로운 프로그램이 사용할 수 있다고 추정되는 메모리.

### 실습 13 — 메모리 사용률 계산

```bash
awk '
  $1=="MemTotal:" {total=$2}
  $1=="MemAvailable:" {available=$2}
  END {
    if(total<=0 || available<0 || available>total) exit 1
    printf "MEM: %.2f%%\n", 100*(total-available)/total
  }
' /proc/meminfo
```

공식은 (전체-사용 가능)/전체×100입니다. monitor.sh의 mem_percent는 항목이 실제 존재하는지도 확인하고 비정상 데이터는 오류로 처리합니다. swap 사용률이나 개별 앱의 메모리 비율과는 다른 지표입니다.

## 7.8 디스크 사용률 수집 기능 구현

디스크는 파일과 로그를 저장하는 공간입니다. 미션은 루트 파일시스템(/)의 사용률을 요구합니다.

### 실습 14 — 실제 루트 파일시스템 사용률 확인

```bash
df -h /
df -P /
df -P / | awk 'NR==2 {print $5}'
```

| 명령/옵션 | 설명 |
|---|---|
| df | Disk Free, 파일시스템 용량 조회 |
| -h | 읽기 쉬운 단위 출력 |
| -P | 비교적 일정한 POSIX 형식 출력 |
| / | 루트 파일시스템만 조회 |
| NR==2 | 두 번째 행(제목 다음 데이터 행) 선택 |
| $5 | 다섯 번째 항목(사용률) |

예상 형식: 25%. monitor.sh의 disk_percent는 마지막 % 기호를 제거하여 경고 비교에 사용합니다. df의 사용률은 파일시스템이 보고하는 값이며, 예약 블록 등으로 단순 Used/Size 계산과 다를 수 있습니다.

디스크를 일부러 가득 채우는 실습은 하지 않습니다. 경고 비교는 다음 절의 예시 숫자로 시험합니다.

## 7.9 임계값 경고 기능 구현

임계값(Threshold)은 주어진 기준보다 높으면 경고를 표시하는 값입니다.

| 항목 | 원본 미션 경고 기준 | 기준과 같을 때 |
|---|---:|---|
| CPU | 20% 초과 | 경고 없음 |
| 메모리 | 10% 초과 | 경고 없음 |
| 디스크 | 80% 초과 | 경고 없음 |

미션용 임계값이므로 실제 서비스의 일반 권장값이라는 뜻은 아닙니다. CPU·메모리는 소수점 둘째 자리로 표시·비교하고, 디스크는 df의 정수 사용률을 사용합니다. 따라서 반올림 전 아주 작은 차이는 표현되지 않을 수 있습니다.

### 실습 15 — 안전한 숫자 비교 시험

터미널 B에서 앞서 저장한 스크립트의 함수만 불러옵니다. 직접 실행하는 main 함수는 호출하지 않습니다. 실제 시스템 상태를 변경하거나 부하를 일으키지 않습니다.

```bash
(
  source "$HOME/monitor-ch07.sh"
  warn_if_over CPU 20.00 20
  warn_if_over CPU 20.01 20
  warn_if_over MEM 10.00 10
  warn_if_over MEM 10.01 10
  warn_if_over DISK_USED 80 80
  warn_if_over DISK_USED 81 80
)
```

예상 결과:

```text
[WARNING] CPU 20.01% > 20%
[WARNING] MEM 10.01% > 10%
[WARNING] DISK_USED 81% > 80%
```

warn_if_over의 awk는 값이 기준보다 클 때 성공 코드를 반환합니다. 경고를 출력해도 함수는 0으로 돌아오므로 다음 측정과 최종 출력이 계속됩니다. 실제 메모리·디스크를 고의로 소진시키지 않아도 경계값을 시험할 수 있습니다.

## 7.10 종료 코드 및 예외 처리 구현

종료 코드(Exit Code)는 프로그램이 호출자에게 반환하는 정수입니다.

| 코드 | 제7장 의미 |
|---|---|
| 0 | 프로세스·포트 확인 및 자원 측정 완료. 경고가 있더라도 계속 수행 |
| 1 | 제공 앱 프로세스 또는 TCP 15034 소켓 상태 이상/식별 불가 |
| 2 | 잘못된 실행 환경, 필수 명령 없음, 자원 수집 실패 등 교재에서 구분한 오류 |

코드 2는 운영상의 오류를 구별하기 위해 추가한 설계이며 원본 미션에서 요구한 필수 코드 1을 바꾸지 않습니다. 방화벽 조회 UNKNOWN은 상태 검증이 미완료라는 경고이지 활성 상태가 정상이라는 뜻이 아닙니다.

### 실습 16 — 소켓 판별 로직을 모의 데이터로 확인

아래 데이터는 실제 서버가 아니라 시험용 문자열입니다. 포트를 열거나 프로세스를 종료하지 않습니다.

```bash
(
  source "$HOME/monitor-ch07.sh"
  DATA='LISTEN 0 5 0.0.0.0:15034 0.0.0.0:* users:(("agent",pid=123,fd=3))'
  find_listener_pid "$DATA" 123
  if find_listener_pid "$DATA" 12; then
    echo "[ERROR] 다른 PID를 오인함"
  else
    echo "[OK] 다른 PID는 거부"
  fi
  if find_listener_pid 'LISTEN 0 5 127.0.0.1:15034 0.0.0.0:* users:(("agent",pid=123,fd=3))' 123; then
    echo "[ERROR] 주소를 오인함"
  else
    echo "[OK] 로컬 전용 주소는 거부"
  fi
)
```

예상 출력:

```text
123
[OK] 다른 PID는 거부
[OK] 로컬 전용 주소는 거부
```

### 실습 17 — 문법과 실행 권한 구분

```bash
bash -n "$HOME/monitor-ch07.sh"
printf '문법 검사 종료 코드: %s\n' "$?"
```

정상 문법이면 출력이 없고 종료 코드가 0입니다. 문법 검사가 성공해도 실제 동작까지 성공한다는 의미는 아닙니다.

스크립트는 측정 전후에 프로세스와 포트를 확인해 중간에 앱이 종료되면 성공 결과를 내보내지 않습니다. 프로세스·포트 상태는 확인한 시점의 관측값이므로 검사 직후에도 상태가 바뀔 수 있습니다.

## 7.11 스크립트 소유자 및 그룹 설정

원본 미션에서 요구하는 실행 파일은 다음과 같습니다.

| 항목 | 값 |
|---|---|
| 경로 | /home/agent-admin/agent-app/bin/monitor.sh |
| 소유자 | agent-dev |
| 그룹 | agent-core |
| 권한 | 750 |
| 실행 사용자 | agent-admin |

제5장에서 bin은 agent-dev:agent-core, 2750으로 준비했습니다. 운영 계정은 그룹 권한으로 스크립트를 읽고 실행하고, 테스트 계정은 접근하지 못합니다.

### 실습 18 — 개발자 소유로 배치

터미널 B에서만 실행합니다. 기존 운영 파일을 덮어쓰지 않습니다.

```bash
(
  set -e
  [ "$(uname -s)" = Linux ] && [ "$(hostname)" = codyssey-linux-lab ] && [ "$(id -u)" != 0 ] || exit 1
  sudo -n true
  SOURCE="$HOME/monitor-ch07.sh"
  BASE=/home/agent-admin/agent-app
  TARGET="$BASE/bin/monitor.sh"
  [ -f "$SOURCE" ] && [ ! -L "$SOURCE" ] || exit 1
  [ "$(git hash-object "$SOURCE")" = b35cb8e96933235e2aa306c933a68b6dd917dbce ] || {
    echo "[STOP] 제7장 원본 파일과 내용이 다릅니다."; exit 1;
  }
  bash -n "$SOURCE"
  for D in /home /home/agent-admin "$BASE" "$BASE/bin"; do
    sudo -n test -d "$D" && ! sudo -n test -L "$D" || exit 1
  done
  [ "$(sudo -n stat -c '%U:%G:%a' "$BASE/bin")" = agent-dev:agent-core:2750 ] || exit 1
  if sudo -n test -e "$TARGET" || sudo -n test -L "$TARGET"; then
    echo "[STOP] 기존 monitor.sh를 보존합니다."
    exit 1
  fi
  sudo -n install -o agent-dev -g agent-core -m 640 "$SOURCE" "$TARGET"
  sudo -n stat -c '%a %U:%G %n' "$TARGET"
  sudo -n -u agent-dev -- bash -n "$TARGET"
)
```

install은 지정 파일을 복사하고 소유자(-o), 그룹(-g), 권한(-m)을 함께 설정합니다. 이 단계는 먼저 640으로 읽기·쓰기 권한을 준비하고 다음 절에서 실행 권한을 추가합니다. 기존 monitor.sh가 있는 경우 내용·소유권을 확인하여 이번 실습의 파일인지 판단하세요.

## 7.12 스크립트 실행 권한 750 설정

### 실습 19 — 지정 파일 하나에만 실행 권한 추가

```bash
(
  set -e
  [ "$(uname -s)" = Linux ] && [ "$(hostname)" = codyssey-linux-lab ] && [ "$(id -u)" != 0 ] || exit 1
  sudo -n true
  TARGET=/home/agent-admin/agent-app/bin/monitor.sh
  sudo -n test -f "$TARGET" && ! sudo -n test -L "$TARGET" || exit 1
  [ "$(sudo -n stat -c '%U:%G:%a' "$TARGET")" = agent-dev:agent-core:640 ] || exit 1
  sudo -n -u agent-dev -- chmod 750 "$TARGET"
  sudo -n stat -c '%a %U:%G %n' "$TARGET"
  sudo -n -u agent-admin -- test -r "$TARGET"
  sudo -n -u agent-admin -- test -x "$TARGET"
  sudo -n -u agent-test -- id
  if sudo -n -u agent-test -- test -r "$TARGET" || sudo -n -u agent-test -- test -x "$TARGET"; then
    echo "[STOP] 테스트 계정 접근이 허용되어 있습니다."
    exit 1
  fi
  echo "[OK] 운영 계정 실행 허용, 테스트 계정 접근 차단"
)
```

750은 소유자 rwx(7), 그룹 r-x(5), 기타 사용자 --- (0)입니다. chmod를 파일 소유자인 agent-dev로 실행하므로 파일의 소유권을 유지합니다. sudo 실행 자체의 오류를 접근 차단 성공으로 오인하지 않도록 id 조회가 정상인지도 확인합니다.

예상 권한: -rwxr-x---, agent-dev:agent-core. 제5장의 상위 디렉터리 경로 통과 ACL도 정상이어야 합니다.

## 7.13 관제 스크립트 실행 확인

### 실습 20 — 정상 앱 상태에서 실행

터미널 A에서 제6장의 앱이 실제로 Agent READY를 출력하고 계속 실행 중인지 확인합니다. 터미널 B에서:

```bash
if sudo -n -u agent-admin -H -- /home/agent-admin/agent-app/bin/monitor.sh; then
  echo "종료 코드: 0"
else
  printf '종료 코드: %s\n' "$?"
fi
```

sudo -u agent-admin으로 실행하는 이유는 실제 Cron 실행자와 같은 권한으로 검사하기 위해서입니다. 스크립트는 자체적으로 Root나 잘못된 머신에서 실행하면 중단합니다.

예상 출력 예시(실제 측정 결과 아님):

```text
[OK] Agent process found
[OK] Agent LISTEN port 15034 (PID:1234)
[OK] UFW active
CPU: 25.30%
MEM: 5.20%
DISK_USED: 23%
[WARNING] CPU 25.30% > 20%
[2026-12-12 10:00:00] PID:1234 CPU:25.30% MEM:5.20% DISK_USED:23%
종료 코드: 0
```

미션 앱의 부하 생성 기능 때문에 값은 달라질 수 있습니다. CPU 경고가 나오지 않아도 실제 값이 기준 이하라면 정상입니다. 마지막 줄은 제8장에서 로그 파일에 추가할 형식입니다. 아직 monitor.log에 자동으로 기록되지는 않습니다.

### 실습 21 — 제공 앱 종료 상태에서 오류 시험

터미널 A에서 본인이 실행한 제공 앱만 Ctrl+C로 종료합니다. 기존 서비스의 PID를 강제 종료하지 않습니다. 터미널 B에서:

```bash
ss -ltn '( sport = :15034 )'
if sudo -n -u agent-admin -H -- /home/agent-admin/agent-app/bin/monitor.sh; then
  echo "[확인 필요] 예상하지 않은 성공"
else
  printf '종료 코드: %s\n' "$?"
fi
```

예상: 프로세스 없음 또는 포트 확인 실패 오류와 종료 코드 1. 다른 프로세스가 15034를 쓰고 있더라도 정상으로 판정하면 안 됩니다. 제6장 절차로 본인의 앱을 다시 시작하고 실습 20을 반복합니다.

### 실습 22 — 방화벽과 임계값 분기 복습

실제 UFW를 비활성화하지 않고 다음처럼 모의 출력으로 ACTIVE, INACTIVE, UNKNOWN 분기를 확인할 수 있습니다. 이 블록의 sudo는 해당 서브셸 안에서만 쓰이는 모의 함수이며 실제 관리자 명령을 실행하지 않습니다.

```bash
(
  source "$HOME/monitor-ch07.sh"
  sudo() { printf 'Status: active\n'; }
  firewall_state
  sudo() { printf 'Status: inactive\n'; }
  firewall_state
  sudo() { return 1; }
  firewall_state
)
```

예상 출력: ACTIVE, INACTIVE, UNKNOWN. 실습 15의 경계값 시험도 복습하세요. 실제 방화벽 비활성화와 복구 시험은 제12장에 해당하며, 승인된 독립 실습 환경과 복구 콘솔을 확보한 경우에만 합니다.

### 실습 23 — 자주 발생하는 문제와 해결

| 증상 | 확인 사항 |
|---|---|
| Run only on codyssey-linux-lab as agent-admin | 머신 이름 및 실제 실행 사용자 확인 |
| Agent app process not found | 제6장 앱 실행, 실제 바이너리 경로, PID 권한 확인 |
| Agent does not own 0.0.0.0:15034 LISTEN | ss의 주소·PID 확인. 다른 앱이나 로컬 전용 주소를 정상으로 처리하지 않음 |
| UFW status unknown | 관리자 승인 및 제한 조회 권한 확인. 상태 불명으로 기록 |
| CPU measurement failed | /proc/stat 접근, 누적 시간 변화, VM 통계 확인 |
| Memory measurement failed | MemTotal, MemAvailable 항목 존재 확인 |
| Disk measurement failed | df -P /의 두 번째 행과 사용률 형식 확인 |
| Permission denied | bin, 상위 홈 ACL, 소유자·그룹, 750 권한 확인 |
| 경고가 나와도 종료 코드 0 | 자원 경고는 실행 계속가 원본 요구사항 |
| monitor.log가 없음 | 제8장에서 누적 로깅 구현 예정 |

### 이번 문서 및 소스코드 자체 검증

제7장 소스의 Git 객체 식별값을 일치시키고 독립 Linux 환경에서 bash -n 문법 검사를 수행했습니다. 실제 시스템 자원 읽기, 경고 경계값, 소켓 PID·주소 판별, UFW 모의 상태, main의 정상·장애·측정 오류 분기 등 총 26개 확인을 통과했습니다.

이는 별도의 모의/단위 시험 결과입니다. 학교 iMac의 Ubuntu, 실제 제공 바이너리의 실행과 실제 UFW 상태 조회를 통합 시험한 결과는 아닙니다. 이 장의 실습을 실행한 뒤 실제 증빙을 확보해야 합니다.

### 제7장 마무리

monitor.sh는 앱 프로세스·포트, 방화벽 상태, CPU·메모리·디스크 사용률, 임계값 경고 및 종료 코드를 처리하는 기반입니다. 실제 로그 기록과 파일 용량 관리는 아직 미구현이며 전체 미션 완료 상태가 아닙니다.

다음 제8장에서는 이 스크립트의 정상 측정 마지막 한 줄을 /var/log/agent-app/monitor.log에 안전하게 누적하고 최대 10MB/10개 파일을 유지하도록 확장합니다.

### 참고 자료

- [Ubuntu 공식 방화벽 안내](https://ubuntu.com/server/docs/security-firewall/)
- [Ubuntu 24.04 visudo 매뉴얼](https://manpages.ubuntu.com/manpages/noble/man8/visudo.8.html)
- [Linux proc_stat 매뉴얼](https://man7.org/linux/man-pages/man5/proc_stat.5.html)
- [Linux proc_meminfo 매뉴얼](https://man7.org/linux/man-pages/man5/proc_meminfo.5.html)

[전체 따라하기 목차로 돌아가기](../README.md)
