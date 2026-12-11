# 제8장. 로그 기록 및 관리

> 미션 B4-1 — Linux Monitor(리눅스 시스템 관제 및 자동화)
>
> 대상: Bash와 리눅스 로그를 처음 배우는 입문자
>
> 목표: 제7장 monitor.sh의 정상 측정 결과를 monitor.log에 누적하고, 각 파일 최대 10MB, 현재 파일을 포함하여 최대 10개를 유지한다.

[전체 목차](../README.md) | [이전 장: 제7장 시스템 관제 스크립트 개발](CH07-SYSTEM-MONITORING-SCRIPT.md) | [제8장 monitor.sh 원본](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/blob/364c50fe1502cfbf97876a8f531c86c589cf9ba0/scripts/monitor.sh)

## 시작하기 전에

- 제2~7장을 완료한 별도 Ubuntu 실습 머신 codyssey-linux-lab에서만 진행합니다.
- 제공 앱은 제6장 방식으로 일반 사용자 agent-admin으로 실행합니다. 기존 MCP, 터널, Codex 운영 머신을 변경하지 않습니다.
- 제5장의 /var/log/agent-app 권한(agent-admin:agent-core, 2770 및 기본 ACL)을 유지합니다.
- 기존 monitor.sh의 프로세스 및 포트 이상 종료 코드 1, CPU 20%·메모리 10%·디스크 80% 초과 경고를 유지합니다. UFW가 비활성이면 경고하고 계속하며, 상태 조회 실패는 UNKNOWN 경고입니다.
- 로그 기록 실패는 종료 코드 2로 처리합니다. 장애·경고 메시지는 콘솔에 표시하며, 정상 측정이 완료된 경우에만 지정 형식의 자원 로그를 추가합니다.
- 원본 미션의 '10MB/10개'를 이 교재에서는 10MB=10,000,000바이트, 현재 monitor.log 1개와 과거 로그 9개로 해석합니다. 별도의 logrotate 작업을 중복 등록하지 않고 Bash 안에서 직접 관리합니다.
- 실제 로그를 강제로 크게 만들거나 삭제하지 않습니다. 순환 시험은 새 임시 디렉터리와 작은 시험 한도로 수행합니다.
- 명령 블록만 복사해 붙여넣으세요. 예시 출력은 입력하지 않습니다. sudo -n은 관리자 비밀번호 입력을 요청하지 않고 권한 부족 시 실패합니다.

| 터미널 | 사용자 | 역할 |
|---|---|---|
| A | agent-admin | 제6장 제공 앱 실행 및 종료 |
| B | 기존 실습 진행자 | 스크립트 준비·배치·조회 및 시험 |

macOS에서 각 터미널을 열어 `orb -m codyssey-linux-lab`으로 접속합니다. 독립 VM을 사용한다면 해당 VM의 직접 콘솔에서 진행합니다.

## 장별 세부 목차

- [8.1 로그(Log, 실행 기록)의 개념](#81-로그log-실행-기록의-개념)
- [8.2 monitor.log 파일 생성](#82-monitorlog-파일-생성)
- [8.3 날짜 및 시간 기록](#83-날짜-및-시간-기록)
- [8.4 프로세스 ID 기록](#84-프로세스-id-기록)
- [8.5 CPU 사용률 기록](#85-cpu-사용률-기록)
- [8.6 메모리 사용률 기록](#86-메모리-사용률-기록)
- [8.7 디스크 사용률 기록](#87-디스크-사용률-기록)
- [8.8 로그 출력 형식 구현](#88-로그-출력-형식-구현)
- [8.9 로그 누적 기록 구현](#89-로그-누적-기록-구현)
- [8.10 로그 파일 최대 용량 10MB 설정](#810-로그-파일-최대-용량-10mb-설정)
- [8.11 로그 파일 최대 10개 유지](#811-로그-파일-최대-10개-유지)
- [8.12 로그 순환 관리(Log Rotation)](#812-로그-순환-관리log-rotation)

## 8.1 로그(Log, 실행 기록)의 개념

로그는 컴퓨터가 언제 무엇을 했는지 남기는 기록입니다. 화면에만 표시한 CPU 사용률은 터미널을 닫으면 확인하기 어렵지만, 로그 파일에 저장하면 과거 상태를 비교할 수 있습니다.

| 구분 | 의미 |
|---|---|
| 콘솔 출력 | 현재 터미널에 표시하는 메시지 |
| 표준 출력(stdout) | 일반적인 명령 실행 결과 |
| 표준 오류(stderr) | 오류 메시지 출력 통로 |
| 로그 파일 | 나중에 읽을 수 있도록 저장한 기록 |
| 타임스탬프(Timestamp) | 기록 시점의 날짜와 시간 |
| 로그 순환(Log Rotation) | 일정 크기 또는 기간에 도달한 로그를 별도 파일로 보관하고 새 로그를 시작하는 방법 |

이번 미션에서 저장하는 것은 CPU·메모리·디스크를 포함한 관제 기록입니다. 제공 앱 자체의 다른 로그 파일은 삭제하거나 이름을 변경하지 않습니다.

### 실습 1 — 실습 머신과 필수 명령 확인

Ubuntu 터미널 B:

```bash
hostname
whoami
id
command -v stat
command -v flock
command -v date
command -v tail
command -v git
```

hostname은 머신 이름을, whoami와 id는 사용자 및 권한을 확인합니다. command -v는 해당 명령이 설치되어 있는지 경로를 보여줍니다. flock은 파일 잠금을 관리하며 Ubuntu에서는 보통 util-linux 패키지에 포함됩니다. 없으면 제2장 설치 절차와 관리자 정책을 확인합니다.

머신 이름이 codyssey-linux-lab이 아니면 실제 변경 실습을 하지 않습니다.

### 실습 2 — 임시 로그로 출력과 저장의 차이 체험

```bash
(
  set -e
  D=$(mktemp -d)
  printf '첫 번째 기록\n' > "$D/sample.log"
  printf '두 번째 기록\n' >> "$D/sample.log"
  cat "$D/sample.log"
  wc -l "$D/sample.log"
  rm -- "$D/sample.log"
  rmdir -- "$D"
)
```

| 문법 | 설명 |
|---|---|
| mktemp -d | 이름이 겹치지 않는 새 임시 폴더 생성 |
| > | 출력으로 파일 생성 또는 기존 내용 덮어쓰기 |
| >> | 기존 내용 끝에 추가 |
| cat | 파일 내용 출력 |
| wc -l | 줄 수 확인 |
| rm / rmdir | 실습에서 만든 파일과 빈 폴더만 정리 |

예상: 두 문장이 모두 출력되고 줄 수는 2입니다. 실제 로그에는 >가 아니라 >>를 사용합니다.

## 8.2 monitor.log 파일 생성

최종 경로는 /var/log/agent-app/monitor.log입니다. 운영 계정 agent-admin이 처음 성공적으로 관제하면 자동 생성됩니다. 다른 사용자나 Root가 임의로 파일을 만들어 소유권을 혼동시키지 않습니다.

### 실습 3 — 로그 디렉터리 및 ACL 확인

```bash
sudo -n stat -c '%a %U:%G %n' /var/log/agent-app
sudo -n getfacl -p /var/log/agent-app
sudo -n -u agent-admin -- test -w /var/log/agent-app && echo "[OK] 운영 계정 쓰기 가능"
sudo -n -u agent-dev -- test -w /var/log/agent-app && echo "[OK] 개발 계정 쓰기 가능"
sudo -n -u agent-test -- id
if sudo -n -u agent-test -- test -x /var/log/agent-app; then
  echo "[STOP] 테스트 사용자 접근 권한 확인 필요"
else
  echo "[예상] 테스트 사용자 경로 통과 불가"
fi
```

stat -c의 %a는 숫자 권한, %U는 소유자, %G는 그룹, %n은 경로입니다. getfacl은 접근 제어 목록과 상속 규칙을 보여줍니다. test -w는 쓰기 권한, test -x는 디렉터리 통과 권한을 확인합니다.

예상 디렉터리: 2770 agent-admin:agent-core. 실제 sudo 실행 자체가 실패했을 때 접근 차단 성공으로 판단하지 않습니다.

### 실습 4 — 기존 로그 확인(삭제하지 않음)

```bash
sudo -n -u agent-admin -- ls -la /var/log/agent-app
sudo -n -u agent-admin -- find /var/log/agent-app -maxdepth 1 -name 'monitor.log*' -print
```

기존 monitor.log가 있다면 출처와 권한을 확인합니다. 제8장 구현은 기존 관리 대상이 일반 파일이며 그룹이 agent-core, 권한이 660, 하드링크 수가 1이고 최대 크기 이하인 경우에만 이어서 관리합니다. 심볼릭 링크, 초과 용량, 예상 외 확장자나 번호가 있으면 오류로 중단합니다.

기존 자료는 임의로 truncate(내용 잘라내기), chmod 777, rm -rf하지 않습니다. 필요한 경우 별도 보존 후 관리자와 이전 정책을 확인합니다.

## 8.3 날짜 및 시간 기록

### 실습 5 — 시간 출력 형식 이해

```bash
date
date '+%Y-%m-%d %H:%M:%S'
```

| 서식 | 의미 |
|---|---|
| %Y | 네 자리 연도 |
| %m / %d | 월 / 일 |
| %H / %M / %S | 시(24시간제) / 분 / 초 |

예상 형식: 2026-12-12 10:00:00. 실제 값은 다릅니다. 스크립트는 실습 머신의 현재 시간대 기준으로 기록합니다. 날짜가 이상하면 timedatectl 등의 조회로 설정을 확인하고 임의로 시계를 변경하지 않습니다.

## 8.4 프로세스 ID 기록

### 실습 6 — 실제 앱 소켓의 PID 확인

터미널 A에서 제6장 제공 앱을 실행한 상태에서 터미널 B:

```bash
sudo -n -u agent-admin -H -- ss -4 -H -ltnp '( sport = :15034 )'
```

ss의 -p는 소켓 소유 프로세스를 표시합니다. pid= 뒤의 숫자가 프로세스 번호입니다. 제7장과 동일하게 실제 제공 바이너리의 실행 경로와 TCP 15034 소켓 소유 PID를 함께 검사합니다. 앱이 종료되어 있거나 다른 프로그램이 해당 포트를 보유하면 정상 관제 로그를 추가하지 않습니다.

## 8.5 CPU 사용률 기록

### 실습 7 — 예시 CPU 값을 형식화하기

```bash
CPU=25.30
printf 'CPU:%s%%\n' "$CPU"
```

예상 출력: CPU:25.30%. 이는 예시 숫자이며 실제 측정 결과가 아닙니다. 최종 스크립트는 제7장 cpu_percent의 /proc/stat 두 시점 차이 계산을 그대로 사용합니다. uptime의 평균 부하와 CPU 사용률은 다른 값입니다.

## 8.6 메모리 사용률 기록

### 실습 8 — 실제 Linux 메모리 정보 읽기

```bash
free -h
grep -E '^(MemTotal|MemAvailable):' /proc/meminfo
```

free -h는 사람이 읽기 쉬운 단위로 표시하고 grep은 전체 메모리와 사용 가능 메모리 행을 찾습니다. 최종 스크립트는 (전체-사용 가능)/전체×100을 계산해 MEM:5.20% 같은 형식으로 출력합니다. 메모리를 일부러 소진할 필요는 없습니다.

## 8.7 디스크 사용률 기록

### 실습 9 — 루트 디스크 사용률 확인

```bash
df -P /
df -P / | awk 'NR==2 {print $5}'
```

df는 파일시스템 용량을 확인합니다. -P는 일정한 POSIX 출력 형식이고 /는 루트 파일시스템입니다. awk의 NR==2는 데이터 행, $5는 사용률 열입니다. 최종 로그에는 DISK_USED:23%와 같은 값을 사용합니다.

## 8.8 로그 출력 형식 구현

원본 미션의 기록 형식은 다음과 같습니다.

```text
[YYYY-MM-DD HH:MM:SS] PID:... CPU:..% MEM:..% DISK_USED:..%
```

### 실습 10 — 다섯 값을 한 줄로 만들기

```bash
(
  timestamp=$(date '+%Y-%m-%d %H:%M:%S')
  pid=1234
  cpu=25.30
  mem=5.20
  disk=23
  printf -v record '[%s] PID:%s CPU:%s%% MEM:%s%% DISK_USED:%s%%' "$timestamp" "$pid" "$cpu" "$mem" "$disk"
  printf '%s\n' "$record"
)
```

- $(명령)은 명령의 출력값을 변수에 저장합니다.
- printf -v record는 화면에 즉시 출력하지 않고 문자열을 record 변수에 저장합니다.
- %s는 문자열 자리, %%는 실제 % 문자입니다.
- 마지막 printf는 완성된 문자열과 줄바꿈 하나를 출력합니다.

예상 예시:

```text
[2026-12-12 10:00:00] PID:1234 CPU:25.30% MEM:5.20% DISK_USED:23%
```

PID와 사용률은 예시입니다. 최종 monitor.sh는 실제 측정 결과를 사용하며 방화벽 경고와 ERROR 문구를 이 정형화된 자원 로그에 섞지 않습니다. 따라서 제10장에서 통계를 계산할 때 일관된 형식을 활용할 수 있습니다.

## 8.9 로그 누적 기록 구현

### 실습 11 — 제8장 스크립트 원본 준비

기존 Git 작업 파일을 덮어쓰지 않고 제8장 커밋의 정확한 파일만 별도 홈 파일로 가져옵니다.

```bash
(
  set -e
  set -o pipefail
  [ "$(uname -s)" = Linux ] && [ "$(hostname)" = codyssey-linux-lab ] || exit 1
  REPO="$HOME/workspaces/codyssey-ai-team-tools-linux-monitor"
  SOURCE="$HOME/monitor-ch08.sh"
  case "$(git -C "$REPO" remote get-url origin)" in
    https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor.git|https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor|git@github.com:MetaStudy999/codyssey-ai-team-tools-linux-monitor.git) ;;
    *) echo "[STOP] 저장소 주소 확인"; exit 1 ;;
  esac
  if [ -e "$SOURCE" ] || [ -L "$SOURCE" ]; then
    echo "[STOP] 기존 실습 파일 보존: $SOURCE"; exit 1
  fi
  GIT_TERMINAL_PROMPT=0 git -C "$REPO" fetch origin main
  umask 077
  set -o noclobber
  git -C "$REPO" show 364c50fe1502cfbf97876a8f531c86c589cf9ba0:scripts/monitor.sh > "$SOURCE"
  bash -n "$SOURCE"
  [ "$(git hash-object "$SOURCE")" = 50cafad5fb7414bfbdb9434613a7e19531cd079e ]
  echo "[OK] 제8장 소스 준비: $SOURCE"
)
```

git fetch는 원격 이력을 가져올 뿐 현재 작업 파일을 변경하지 않습니다. git show 커밋:경로는 해당 시점의 파일 내용을 읽습니다. bash -n은 문법 검사이며 git hash-object는 원본과 정확히 동일한 파일인지 확인합니다. 기존 파일이 있으면 덮어쓰지 않습니다.

### 실습 12 — 제8장 전체 Bash 소스코드

이미 실습 11을 완료했다면 다시 입력하지 않아도 됩니다. 직접 작성할 경우 아래 코드를 새 monitor-ch08.sh 파일에 저장하고 문법 및 해시를 확인합니다.

```bash
#!/bin/bash
# B4-1 Chapter 8: health checks, resource sampling, logging and rotation.
set -u
set -o pipefail
export LC_ALL=C
export PATH=/usr/sbin:/usr/bin:/sbin:/bin

AGENT_HOME=/home/agent-admin/agent-app
AGENT_PORT=15034
CPU_LIMIT=20
MEM_LIMIT=10
DISK_LIMIT=80
LOG_DIR=/var/log/agent-app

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

# Append one successful sample; active file + nine archives = ten log files.
append_log() (
  local dir="$1" line="$2" limit="${3:-10000000}"
  local log lock expected_group p size bytes i
  export LC_ALL=C
  umask 007
  [[ "$limit" =~ ^[1-9][0-9]*$ && ${#limit} -le 9 ]] || return 1
  [[ -d "$dir" && ! -L "$dir" && -w "$dir" ]] || return 1
  [[ "$line" != *$'\n'* && "$line" != *$'\r'* && -n "$line" ]] || return 1
  bytes=$((${#line}+1))
  (( bytes <= limit )) || return 1
  expected_group=$(stat -c '%g' -- "$dir") || return 1
  log="$dir/monitor.log"
  lock="$dir/.monitor.lock"

  # Existing files must be regular, not links, and have the expected group/mode.
  safe_file() {
    [[ -f "$1" && ! -L "$1" ]] &&
      [[ "$(stat -c '%g:%a:%h' -- "$1")" == "$expected_group:660:1" ]]
  }
  if [[ ! -e "$lock" && ! -L "$lock" ]]; then
    (set -o noclobber; : > "$lock") 2>/dev/null || true
  fi
  safe_file "$lock" || return 1
  exec 9>> "$lock" || return 1
  flock -x -w 10 9 || return 1

  # Refuse legacy numbered archives outside the managed set.
  for p in "$log".*; do
    [[ -e "$p" || -L "$p" ]] || continue
    case "$p" in
      "$log".[1-9]) ;;
      *) printf '[ERROR] Unmanaged log archive: %s\n' "$p" >&2; return 1 ;;
    esac
  done
  for p in "$log" "$log".[1-9]; do
    [[ -e "$p" || -L "$p" ]] || continue
    safe_file "$p" || return 1
    size=$(stat -c '%s' -- "$p") || return 1
    (( size <= limit )) || return 1
  done

  size=0
  if [[ -e "$log" ]]; then
    size=$(stat -c '%s' -- "$log") || return 1
  fi
  if (( size + bytes > limit )); then
    # Only the oldest managed archive may be removed.
    if [[ -e "$log.9" ]]; then rm -- "$log.9" || return 1; fi
    for ((i=8; i>=1; i--)); do
      if [[ -e "$log.$i" ]]; then
        mv -T -- "$log.$i" "$log.$((i+1))" || return 1
      fi
    done
    mv -T -- "$log" "$log.1" || return 1
  fi
  if [[ ! -e "$log" && ! -L "$log" ]]; then
    (set -o noclobber; : > "$log") || return 1
  fi
  safe_file "$log" || return 1
  printf '%s\n' "$line" >> "$log" || return 1
)

main() {
  local expected candidates listeners pid fw cpu mem disk timestamp record
  if [[ "$(uname -s)" != Linux || "$(hostname)" != codyssey-linux-lab ||
        "$(id -u)" == 0 || "$(id -un)" != agent-admin ]]; then
    fail_measure "Run only on codyssey-linux-lab as agent-admin"; return 2
  fi
  local cmd
  for cmd in ps readlink ss awk grep df date sleep sudo stat flock mv rm; do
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
  printf -v record '[%s] PID:%s CPU:%s%% MEM:%s%% DISK_USED:%s%%' "$timestamp" "$pid" "$cpu" "$mem" "$disk"
  if [[ "$(readlink -f -- "$LOG_DIR")" != "$LOG_DIR" ||
        "$(stat -c '%U:%G:%a' -- "$LOG_DIR" 2>/dev/null)" != agent-admin:agent-core:2770 ]]; then
    fail_measure "Log directory missing or permissions differ from Chapter 5"; return 2
  fi
  append_log "$LOG_DIR" "$record" ||
    { fail_measure "Log append/rotation failed; inspect permissions, space and archives"; return 2; }
  printf '%s\n' "$record"
  printf '[INFO] Log appended: %s/monitor.log\n' "$LOG_DIR"
  return 0
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
  main "$@"
fi
```

새 append_log 함수는 로그 디렉터리, 한 줄 문자열, 크기 한도를 인수로 받습니다. main은 기존 제7장 검사와 자원 수집을 거친 뒤 로그 경로·권한을 확인하고 append_log를 호출합니다. 로그 추가가 성공한 후에만 [INFO] Log appended를 출력합니다. 실패하면 종료 코드 2로 반환합니다.

### 실습 13 — 기존 제7장 파일을 보존하고 제8장 배치

터미널 B에서 실행합니다. 제9장의 Cron은 아직 등록하지 않은 상태여야 하며 실행 중인 monitor.sh 또는 다른 로그 순환 도구가 없는지 확인합니다. 자동 실행이 이미 있다면 중단하고 먼저 실행 일정을 확인하세요.

```bash
(
  set -e
  [ "$(uname -s)" = Linux ] && [ "$(hostname)" = codyssey-linux-lab ] && [ "$(id -u)" != 0 ] || exit 1
  sudo -n true
  SOURCE="$HOME/monitor-ch08.sh"
  TARGET=/home/agent-admin/agent-app/bin/monitor.sh
  [ -f "$SOURCE" ] && [ ! -L "$SOURCE" ] || exit 1
  [ "$(git hash-object "$SOURCE")" = 50cafad5fb7414bfbdb9434613a7e19531cd079e ] || exit 1
  bash -n "$SOURCE"
  for D in /home /home/agent-admin /home/agent-admin/agent-app /home/agent-admin/agent-app/bin; do
    sudo -n test -d "$D" && ! sudo -n test -L "$D" || exit 1
  done
  [ "$(sudo -n stat -c '%U:%G:%a' "$(dirname "$TARGET")")" = agent-dev:agent-core:2750 ] || exit 1
  sudo -n test -f "$TARGET" && ! sudo -n test -L "$TARGET" || exit 1
  [ "$(sudo -n stat -c '%U:%G:%a' "$TARGET")" = agent-dev:agent-core:750 ] || exit 1
  [ "$(sudo -n git hash-object "$TARGET")" = b35cb8e96933235e2aa306c933a68b6dd917dbce ] || {
    echo "[STOP] 현재 파일이 제7장 원본과 다릅니다. 기존 수정본 보존"; exit 1;
  }
  BACKUP=$(sudo -n mktemp -d /root/b4-1-ch08.XXXXXXXX)
  sudo -n cp -a -- "$TARGET" "$BACKUP/monitor-ch07.sh"
  printf '제7장 복구 파일: %s/monitor-ch07.sh\n' "$BACKUP"
  TEMP=$(sudo -n mktemp "$(dirname "$TARGET")/.monitor-ch08.XXXXXXXX")
  sudo -n install -o agent-dev -g agent-core -m 750 "$SOURCE" "$TEMP"
  sudo -n -u agent-dev -- bash -n "$TEMP"
  [ "$(sudo -n git hash-object "$TEMP")" = 50cafad5fb7414bfbdb9434613a7e19531cd079e ] || exit 1
  sudo -n mv -T -- "$TEMP" "$TARGET"
  sudo -n stat -c '%a %U:%G %n' "$TARGET"
  [ "$(sudo -n git hash-object "$TARGET")" = 50cafad5fb7414bfbdb9434613a7e19531cd079e ]
  sudo -n -u agent-admin -- test -x "$TARGET"
  echo "[OK] 제8장 스크립트 배치 완료"
)
```

cp -a는 이전 파일의 속성을 유지한 백업을 생성합니다. install의 -o, -g, -m은 소유자, 그룹, 권한을 지정합니다. 임시 파일을 검사한 후 같은 디렉터리 안에서 mv -T로 교체하므로 반쯤 작성된 파일이 실행되는 위험을 줄입니다. 이전 제7장과 다른 사용자 수정본이라면 자동 교체하지 않습니다.

## 8.10 로그 파일 최대 용량 10MB 설정

10MB를 10,000,000바이트로 정합니다. 컴퓨터 단위 MiB(1,048,576바이트)와 혼동하지 않습니다.

### 실습 14 — 실제 로그 크기 읽기

```bash
sudo -n -u agent-admin -- stat -c '%s bytes %n' /var/log/agent-app/monitor.log
```

아직 정상 측정을 하지 않았다면 파일 없음 오류가 나올 수 있습니다. stat의 %s는 파일의 논리적 길이를 바이트 단위로 출력합니다.

스크립트는 다음 기록의 바이트 수와 현재 크기를 더한 결과가 10,000,000을 초과할 때 **추가하기 전에** 순환합니다. 줄바꿈 1바이트도 계산합니다.

| 현재 길이 | 새 기록 길이 | 결과 |
|---:|---:|---|
| 9,999,900 | 100 | 현재 파일에 추가 |
| 9,999,900 | 101 | 먼저 순환하고 새 파일에 추가 |
| 10,000,001 | 100 | 기존 파일 초과로 중단하고 원인 확인 |

### 실습 15 — 작은 시험 한도로 순환 체험

실제 /var/log를 건드리지 않습니다.

```bash
(
  set -e
  source "$HOME/monitor-ch08.sh"
  D=$(mktemp -d)
  chmod 2770 "$D"
  printf '시험 경로: %s\n' "$D"
  append_log "$D" '12345' 12
  append_log "$D" '67890' 12
  stat -c '%s %n' "$D/monitor.log"
  append_log "$D" 'abcde' 12
  ls -la "$D"
  cat "$D/monitor.log.1"
  cat "$D/monitor.log"
  [ "$(stat -c '%s' "$D/monitor.log.1")" = 12 ]
  [ "$(stat -c '%s' "$D/monitor.log")" = 6 ]
  rm -- "$D/monitor.log" "$D/monitor.log.1" "$D/.monitor.lock"
  rmdir -- "$D"
  echo "[OK] 12바이트 경계값 시험 완료"
)
```

source는 함수 정의를 읽습니다. main은 직접 실행할 때만 시작하므로 이 시험에서는 실제 앱을 관제하지 않습니다. 함수의 세 번째 인수 12는 이 임시 실습에만 쓰는 바이트 한도입니다. 운영 main에서는 기본 한도 10,000,000을 사용합니다.

## 8.11 로그 파일 최대 10개 유지

| 파일 | 의미 |
|---|---|
| monitor.log | 현재 기록 파일 |
| monitor.log.1 | 가장 최근에 순환한 기록 |
| monitor.log.2 ~ monitor.log.8 | 이전 기록 |
| monitor.log.9 | 가장 오래된 보관 기록 |
| .monitor.lock | 동시 쓰기 잠금용 파일(로그 10개 계산에서 제외) |

10개 로그 파일이 모두 10MB라면 논리적 파일 크기의 합계는 최대 100MB입니다. 다른 앱 로그, 파일시스템 메타데이터, 백업은 이 한도에 포함되지 않습니다.

### 실습 16 — 12번 기록하여 10개만 남는지 확인

```bash
(
  set -e
  source "$HOME/monitor-ch08.sh"
  D=$(mktemp -d)
  chmod 2770 "$D"
  for i in {1..12}; do
    append_log "$D" "$(printf '%05d' "$i")" 6
  done
  find "$D" -maxdepth 1 -name 'monitor.log*' -type f | sort
  COUNT=$(find "$D" -maxdepth 1 -name 'monitor.log*' -type f | wc -l)
  echo "로그 파일 개수: $COUNT"
  [ "$COUNT" -eq 10 ]
  [ "$(cat "$D/monitor.log")" = 00012 ]
  [ "$(cat "$D/monitor.log.9")" = 00003 ]
  for f in "$D/monitor.log" "$D/monitor.log".[1-9]; do
    [ "$(stat -c %s "$f")" -le 6 ]
    rm -- "$f"
  done
  rm -- "$D/.monitor.lock"
  rmdir -- "$D"
  echo "[OK] 10개 보관 및 순서 확인"
)
```

for는 반복 실행, printf %05d는 다섯 자리 숫자 표시, find -maxdepth 1은 바로 아래 항목만 검색, -type f는 일반 파일, wc -l은 줄 수, -le는 이하 조건입니다. 12번을 기록하더라도 최신 10개 파일만 유지되어야 합니다.

이 시험에서 만든 파일만 정리합니다. 실제 운영 로그는 이 명령으로 삭제하지 않습니다.

## 8.12 로그 순환 관리(Log Rotation)

### 동작 구조

```mermaid
flowchart TD
  A["정상 측정 결과 한 줄 준비"] --> B["잠금 파일 검사 및 flock"]
  B --> C["현재 및 과거 로그 권한·크기 검사"]
  C --> D{"기존 크기 + 새 기록 > 10MB?"}
  D -->|아니오| E["monitor.log에 누적 기록"]
  D -->|예| F["가장 오래된 .9만 제거"]
  F --> G[".8 → .9 ... .1 → .2"]
  G --> H["monitor.log → monitor.log.1"]
  H --> I["새 monitor.log 생성"]
  I --> E
  E --> J["잠금 해제 / 성공 출력"]
```

flock은 동시에 실행된 관제 작업들이 같은 잠금을 사용하도록 조정합니다. exec 9는 파일 디스크립터(File Descriptor, 열린 파일의 번호) 9를 잠금 파일에 연결하고 flock -x -w 10 9는 최대 10초 동안 배타적 잠금을 시도합니다. 함수가 종료되면 파일 번호가 닫혀 잠금이 해제됩니다.

잠금은 같은 규칙을 지키는 쓰기 작업 사이에서만 유효합니다. agent-core 그룹의 신뢰된 실습 사용자 외에 임의 프로그램이 같은 파일을 직접 수정하지 않는 환경을 전제로 합니다. 동시 악성 파일 교체나 시스템 정전 중 완전한 원자적 복구까지 보장하는 설계는 아닙니다. 별도의 logrotate, 수동 편집, 삭제를 동시에 적용하지 않습니다.

### 실습 17 — 동시 기록 시험(임시 폴더)

```bash
(
  set -e
  source "$HOME/monitor-ch08.sh"
  D=$(mktemp -d)
  chmod 2770 "$D"
  PIDS=()
  for i in {1..10}; do
    append_log "$D" "sample-$i" 10000 &
    PIDS+=("$!")
  done
  for p in "${PIDS[@]}"; do wait "$p"; done
  wc -l "$D/monitor.log"
  [ "$(wc -l < "$D/monitor.log")" -eq 10 ]
  [ "$(sort -u "$D/monitor.log" | wc -l)" -eq 10 ]
  rm -- "$D/monitor.log" "$D/.monitor.lock"
  rmdir -- "$D"
  echo "[OK] 동시 기록 10개 확인"
)
```

&는 백그라운드 실행, $!는 직전 백그라운드 작업 PID, PIDS는 배열, wait는 해당 작업 종료 확인, sort -u는 중복 없는 정렬입니다. 실제 Cron을 등록하지 않고도 동시 실행을 시험할 수 있습니다.

### 실습 18 — 실제 앱을 켜고 로그 누적 확인

터미널 A: 제6장 실습 21에 따라 앱을 시작하고 Agent READY를 확인합니다.

터미널 B:

```bash
sudo -n -u agent-admin -H -- /home/agent-admin/agent-app/bin/monitor.sh
```

정상 실행의 마지막 부분 예시:

```text
[2026-12-12 10:00:00] PID:1234 CPU:25.30% MEM:5.20% DISK_USED:23%
[INFO] Log appended: /var/log/agent-app/monitor.log
```

실제 측정이 성공하고 권한 조건도 맞아야 합니다. 같은 명령을 한 번 더 실행하고:

```bash
sudo -n -u agent-admin -- tail -n 5 /var/log/agent-app/monitor.log
sudo -n stat -c '%a %U:%G %s %n' /var/log/agent-app/monitor.log
sudo -n -u agent-dev -- test -r /var/log/agent-app/monitor.log && echo "[OK] 개발자 읽기"
sudo -n -u agent-dev -- test -w /var/log/agent-app/monitor.log && echo "[OK] 개발자 쓰기 권한"
sudo -n -u agent-test -- id
if sudo -n -u agent-test -- test -r /var/log/agent-app/monitor.log; then
  echo "[STOP] 테스트 사용자 권한 확인 필요"
else
  echo "[예상] 테스트 사용자 읽기 차단"
fi
```

tail -n 5는 최근 5줄을 표시합니다. 정상 로그의 예상 권한은 660, agent-admin:agent-core입니다. 신규 로그가 10MB 경계에서 순환될 수 있으므로 줄 수 증가가 보이지 않을 때에는 .1 파일과 현재 파일도 확인합니다.

### 실습 19 — 실제 앱 종료 시 정상 측정 로그 미추가 확인

터미널 A에서 본인이 시작한 앱을 Ctrl+C로 종료합니다. 터미널 B에서 다른 관제 작업이 실행 중이지 않고 기존 로그가 존재하는 것을 확인한 뒤:

```bash
(
  set -e
  LOG=/var/log/agent-app/monitor.log
  BEFORE=$(sudo -n -u agent-admin -- sha256sum "$LOG")
  RC=0
  sudo -n -u agent-admin -H -- /home/agent-admin/agent-app/bin/monitor.sh || RC=$?
  printf '종료 코드: %s\n' "$RC"
  AFTER=$(sudo -n -u agent-admin -- sha256sum "$LOG")
  [ "$RC" -eq 1 ]
  [ "$BEFORE" = "$AFTER" ]
  echo "[OK] 앱 장애 시 기존 정상 로그 보존"
)
```

sha256sum은 파일 내용의 디지털 지문입니다. 다른 작업이 동시에 로그를 기록하지 않는 환경에서만 비교가 의미 있습니다. 확인 후 앱을 다시 시작합니다.

### 문제 해결 및 복구

| 증상 | 확인 및 조치 |
|---|---|
| Log directory missing or permissions differ | 제5장의 경로, 소유자, 그룹, 2770 권한 확인 |
| Log append/rotation failed | 로그와 잠금 파일의 그룹·660 권한·링크 여부, 남은 디스크, 기존 로그 용량 확인 |
| Unmanaged log archive | .10, .gz 등 다른 정책의 로그가 발견됨. 자동 삭제 금지, 기존 자료 보존 후 정책 정리 |
| 파일이 10개보다 적음 | 순환할 만큼 기록하지 않았다면 정상 |
| 잠금 대기 실패 | 중복 실행이나 장시간 잠금 보유 여부 확인. 잠금 파일을 실행 중에 임의 삭제하지 않음 |
| 종료 코드 1 | 제7장의 앱 프로세스·포트 문제 |
| 종료 코드 2 | 실행환경, 측정, 기록 또는 순환 오류 |
| 로그가 계속 쌓이지 않음 | 앱 실행, 운영 계정 권한, 종료 코드를 순서대로 확인. Cron은 제9장에서 등록 |

제8장 배치 이후 장애가 생기면 제7장 스크립트 백업을 먼저 확인합니다. 원래 백업의 Git 객체 식별값이 b35cb8e96933235e2aa306c933a68b6dd917dbce인지 확인한 뒤 승인된 전용 실습 머신에서 복원합니다. 기존 monitor.log와 보관 로그는 삭제하지 않습니다. 제7장으로 돌아가면 누적 기록 기능은 중단됩니다.

### 작성 및 확인 범위

제8장 신규 append_log 함수는 별도 Linux 컨테이너에서 임시 디렉터리만 사용해 문법 및 동작을 확인했습니다. 일반 생성, 660 권한, 정확한 크기 경계, 순환, 10개 유지, 초과 기록 거부, 빈 줄·여러 줄 거부, 심볼릭 링크·하드링크 거부, 예상 외 파일 보존, 기존 초과 파일 및 잘못된 권한 거부, 동시 기록, UTF-8 바이트 계산, 실제 10,000,000바이트 경계 등을 합계 19개 동작 시험으로 확인했습니다. 레포의 신규 함수 Git 객체 해시도 시험한 코드와 일치합니다.

이는 신규 로그 함수의 격리 시험입니다. 전체 monitor.sh 통합 실행, 학교 iMac의 실제 제공 앱 및 ACL·UFW·Cron 조합 검증을 대신하지 않습니다. 위 실습으로 실제 결과를 확인해야 합니다.

### 제8장 마무리

이번 장을 마치면 정상 자원 측정 결과가 /var/log/agent-app/monitor.log에 쌓이고 최대 10MB/10개 보존 정책이 적용됩니다. 다음 제9장에서는 agent-admin의 Crontab에 매분 실행을 등록하고 실제 자동 로그 증가를 확인합니다.

[전체 따라하기 목차로 돌아가기](../README.md)
