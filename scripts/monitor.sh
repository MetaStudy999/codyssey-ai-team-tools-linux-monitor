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
  [[ "$line" != *  local expected candidates listeners pid fw cpu mem disk timestamp record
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
\n'* && "$line" != *  local expected candidates listeners pid fw cpu mem disk timestamp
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
\r'* && -n "$line" ]] || return 1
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
