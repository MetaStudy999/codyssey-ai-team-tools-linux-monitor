#!/bin/bash
# B4-1 관제: 정상 동작 확인 → 자원 측정 → 경고 → 정상 표본 누적. 기존 백업 코드를 기반으로 한다.
set -u
set -o pipefail
export LC_ALL=C
export PATH=/usr/sbin:/usr/bin:/sbin:/bin

AGENT_HOME=${AGENT_HOME:-/srv/agent-app}
AGENT_PORT=15034
CPU_LIMIT=20
MEM_LIMIT=10
DISK_LIMIT=80
LOG_DIR=/var/log/agent-app

fail_health() { printf '[ERROR] %s\n' "$*" >&2; return 1; } # 앱/포트 비정상: E05
fail_measure() { printf '[ERROR] %s\n' "$*" >&2; return 2; } # 실행 환경·측정·기록 오류

app_path() { # CPU 구조에 맞는 제공 앱의 경로를 반환한다.
  case "$(uname -m)" in
    x86_64) printf '%s\n' "$AGENT_HOME/agent-app-linux-x86" ;;
    aarch64|arm64) printf '%s\n' "$AGENT_HOME/agent-app-linux-arm64" ;;
    *) return 1 ;;
  esac
}

find_app_pids() { # 실행 계정과 실제 실행 파일이 일치하는 프로세스 ID를 찾는다.
  local expected="$1" pid exe pids
  pids=$(ps -u agent-admin -o pid=) || return 1
  while read -r pid; do
    [[ "$pid" =~ ^[0-9]+$ ]] || continue
    exe=$(readlink "/proc/$pid/exe" 2>/dev/null) || continue
    [[ "$exe" == "$expected" ]] && printf '%s\n' "$pid"
  done <<< "$pids"
  return 0
}

find_listener_pid() { # 지정 주소·포트와 실제 소켓 소유 프로세스 ID를 대조한다.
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

firewall_state() { # UFW 활성/비활성/확인 불가를 구분한다. 정책은 변경하지 않는다.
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

cpu_percent() { # 두 시점의 CPU 누적값 차이를 사용률(%)로 변환한다.
  local t1 i1 t2 i2
  read -r t1 i1 < <(cpu_sample)
  [[ "${t1:-}" =~ ^[0-9]+$ && "${i1:-}" =~ ^[0-9]+$ ]] || return 1
  sleep 1 || return 1
  read -r t2 i2 < <(cpu_sample)
  [[ "${t2:-}" =~ ^[0-9]+$ && "${i2:-}" =~ ^[0-9]+$ ]] || return 1
  awk -v a="$t1" -v b="$i1" -v c="$t2" -v d="$i2" 'BEGIN {
    dt=c-a; di=d-b
    if(dt<=0 || di<0 || di>dt) exit 1
    printf "%.10f\n", 100*(dt-di)/dt
  }'
}

mem_percent() { # 전체 메모리 중 사용 가능한 메모리를 제외한 비율을 구한다.
  awk '
    $1=="MemTotal:" {total=$2; got_total=1}
    $1=="MemAvailable:" {available=$2; got_available=1}
    END {
      if(!got_total || !got_available || total<=0 || available<0 || available>total) exit 1
      printf "%.10f\n", 100*(total-available)/total
    }
  ' /proc/meminfo
}

disk_percent() { # 루트 파티션(/) 사용률을 정수로 읽는다.
  df -P / | awk 'NR==2 && $5 ~ /^[0-9]+%$/ {
    sub(/%$/, "", $5); print $5; found=1
  } END { if (!found) exit 1 }'
}

warn_if_over() { # 임계값과 같을 때는 정상, 초과할 때만 경고한다.
  local label="$1" value="$2" limit="$3"
  awk -v label="$label" -v value="$value" -v limit="$limit" '
    BEGIN { if (value + 0 > limit + 0) printf "[WARNING] %s %.10g%% > %s%%\n", label, value, limit }
  '
}

# 정상 표본 한 줄을 안전하게 추가한다. 활성 파일 1개 + 이전 파일 9개 = 최대 10개.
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

main() { # 공식 계정 검사부터 정상 로그 누적까지 관제 순서를 제어한다.
  local expected candidates listeners pid fw cpu mem disk timestamp record
  if [[ "$(uname -s)" != Linux || "$(id -u)" == 0 || "$(id -un)" != agent-admin ]]; then
    fail_measure "Run on the Linux lab as non-root agent-admin"; return 2
  fi
  local cmd
  for cmd in ps readlink ss awk grep df date sleep stat flock mv rm; do
    command -v "$cmd" >/dev/null || { fail_measure "Missing command: $cmd"; return 2; }
  done

  expected=$(app_path) || { fail_measure "Unsupported CPU architecture"; return 2; }
  expected=$(readlink -f -- "$expected") || { fail_health "Cannot resolve agent app path"; return 1; }
  candidates=$(find_app_pids "$expected") || { fail_health "Cannot inspect app processes"; return 1; }
  [[ -n "$candidates" ]] || { fail_health "Agent app process not found: $expected"; return 1; }
  printf '[OK] Agent process found\n'

  listeners=$(ss -4 -H -ltnp "sport = :$AGENT_PORT") || { fail_health "Cannot inspect TCP port"; return 1; }
  pid=$(find_listener_pid "$listeners" "$candidates") ||
    { fail_health "Agent does not own 0.0.0.0:$AGENT_PORT LISTEN"; return 1; }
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
  printf 'CPU: %.2f%%\nMEM: %.2f%%\nDISK_USED: %s%%\n' "$cpu" "$mem" "$disk"
  warn_if_over CPU "$cpu" "$CPU_LIMIT"
  warn_if_over MEM "$mem" "$MEM_LIMIT"
  warn_if_over DISK_USED "$disk" "$DISK_LIMIT"

  # Recheck the socket after sampling, in case the app exited meanwhile.
  candidates=$(find_app_pids "$expected") || { fail_health "Process recheck failed"; return 1; }
  listeners=$(ss -4 -H -ltnp "sport = :$AGENT_PORT") || { fail_health "Port recheck failed"; return 1; }
  pid=$(find_listener_pid "$listeners" "$candidates") || { fail_health "Agent stopped during sampling"; return 1; }

  timestamp=$(date '+%Y-%m-%d %H:%M:%S') || { fail_measure "Timestamp failed"; return 2; }
  printf -v record '[%s] PID:%s CPU:%.2f%% MEM:%.2f%% DISK_USED:%s%%' "$timestamp" "$pid" "$cpu" "$mem" "$disk"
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
