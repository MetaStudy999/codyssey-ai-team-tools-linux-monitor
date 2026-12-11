# B4-1 제10장 실습. cron 자동 실행과 운영 검증

> 실제 격리 Bash 통합 분기 시험 6/6 PASS. 실제 앱·cron·권한 시험 NOT_VERIFIED.

[교안](../chapters/10-cron-and-operational-verification.md) · [평가 안내](../evaluation/EVALUATION_GUIDE.md)

## 실습 10.1 — 임시 환경과 기존 모듈

```bash
work=$(mktemp -d) && cd "$work"
```

실패하면 중단한다. 제7~9장과 동일한 코드를 아래 새 폴더에 작성한다. health.sh는 제7장 monitor.sh의 복사본이며 기존 저장소 파일은 변경하지 않는다.

```bash
cat > health.sh <<'SH'
#!/usr/bin/env bash
# Chapter 7: health checks only. Resource/log stages follow.
export LC_ALL=C
APP_USER=${APP_USER:-agent-admin}
APP_PATH=${APP_PATH:-/srv/agent-app/agent-app-linux-x86}
PORT=15034
FIREWALL=${FIREWALL:-ufw}
find_pid() {
  local pid executable rest
  while read -r pid executable rest; do
    if [[ "$executable" == "$APP_PATH" ]]; then
      printf '%s\n' "$pid"; return 0
    fi
  done < <(ps -u "$APP_USER" -o pid=,args=)
  return 1
}
port_open() {
  local output
  output=$(ss -H -ltn "sport = :$PORT") || return 1
  [[ -n "$output" ]]
}
firewall_active() {
  local output
  case "$FIREWALL" in
    ufw) output=$(sudo -n ufw status 2>/dev/null) || return 1
         grep -qx 'Status: active' <<< "$output" ;;
    firewalld) output=$(firewall-cmd --state 2>/dev/null) || return 1
               [[ "$output" == running ]] ;;
    *) return 1 ;;
  esac
}
main() {
  local pid
  if ! pid=$(find_pid); then
    echo '[ERROR] target process missing'; return 1
  fi
  printf '[OK] process PID:%s\n' "$pid"
  if ! port_open; then
    echo '[ERROR] TCP 15034 not listening or check failed'; return 1
  fi
  echo '[OK] TCP 15034 listening'
  if ! firewall_active; then
    echo '[WARNING] firewall inactive or status unverified'
  fi
  return 0
}
if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then main "$@"; fi
SH
cat > resources.sh <<'SH'
#!/usr/bin/env bash
export LC_ALL=C
cpu_sample() {
  local label u n s idle wait irq soft steal rest
  read -r label u n s idle wait irq soft steal rest < "$1" || return 1
  [[ "$label" == cpu ]] || return 1
  printf '%s %s\n' "$((u+n+s+idle+wait+irq+soft+steal))" "$((idle+wait))"
}
cpu_percent() {
  local total=$(( $3-$1 )) idle=$(( $4-$2 ))
  (( total > 0 && idle >= 0 && idle <= total )) || return 1
  awk -v t="$total" -v i="$idle" 'BEGIN {printf "%.2f\n",100*(t-i)/t}'
}
mem_percent() {
  awk '/^MemTotal:/ {t=$2} /^MemAvailable:/ {a=$2; found=1} END {if(t>0 && found && a>=0 && a<=t) printf "%.2f\n",100*(t-a)/t; else exit 1}' "$1"
}
disk_percent() {
  awk 'NR==2 {v=$5; sub(/%$/, "", v); if(v ~ /^[0-9]+$/) {print v; ok=1}} END {if(!ok) exit 1}'
}
warn_if() {
  local name=$1 value=$2 limit=$3
  [[ "$value" =~ ^[0-9]+([.][0-9]+)?$ ]] || return 1
  if awk -v v="$value" -v l="$limit" 'BEGIN {exit !(v>l)}'; then
    printf '[WARNING] %s %s%% > %s%%\n' "$name" "$value" "$limit"
  fi
  return 0
}
collect_resources() {
  local a b t1 i1 t2 i2 cpu mem disk
  a=$(cpu_sample /proc/stat) || return 1
  sleep 1
  b=$(cpu_sample /proc/stat) || return 1
  read -r t1 i1 <<< "$a"; read -r t2 i2 <<< "$b"
  cpu=$(cpu_percent "$t1" "$i1" "$t2" "$i2") || return 1
  mem=$(mem_percent /proc/meminfo) || return 1
  disk=$(df -P / | disk_percent) || return 1
  printf 'CPU:%s%% MEM:%s%% DISK_USED:%s%%\n' "$cpu" "$mem" "$disk"
  warn_if CPU "$cpu" 20 && warn_if MEM "$mem" 10 && warn_if DISK "$disk" 80
}
SH
cat > log_writer.sh <<'SH'
#!/usr/bin/env bash
# Trusted, dedicated log directory; all writers must use the same lock.
append_log() (
  set -o pipefail
  export LC_ALL=C
  local dir=$1 pid=$2 metrics=$3 limit=${4:-10485760} count=${5:-10}
  local log line bytes size i
  [[ -d "$dir" && ! -L "$dir" && "$pid" =~ ^[0-9]+$ && "$limit" =~ ^[1-9][0-9]*$ && "$count" =~ ^[1-9][0-9]*$ ]] || return 1
  [[ "$metrics" =~ ^CPU:[0-9]+(\.[0-9]+)?%\ MEM:[0-9]+(\.[0-9]+)?%\ DISK_USED:[0-9]+(\.[0-9]+)?%$ ]] || return 1
  log="$dir/monitor.log"
  umask 007
  [[ ! -L "$log.lock" ]] || return 1
  exec 9>>"$log.lock" || return 1
  flock -x 9 || return 1
  for ((i=0;i<count;i++)); do
    local path="$log"
    ((i==0)) || path="$log.$i"
    [[ ! -L "$path" ]] && { [[ ! -e "$path" ]] || [[ -f "$path" ]]; } || return 1
  done
  line="[$(date '+%Y-%m-%d %H:%M:%S')] PID:$pid $metrics"
  bytes=$((${#line}+1))
  ((bytes<=limit)) || return 1
  size=0
  if [[ -f "$log" ]]; then size=$(stat -c %s "$log") || return 1; fi
  if ((size+bytes>limit)); then
    if ((count==1)); then
      : > "$log" || return 1
    else
      for ((i=count-1;i>=2;i--)); do
        if [[ -f "$log.$((i-1))" ]]; then mv -f -- "$log.$((i-1))" "$log.$i" || return 1; fi
      done
      mv -f -- "$log" "$log.1" || return 1
    fi
  fi
  printf '%s\n' "$line" >> "$log"
)
SH
```

## 실습 10.2 — 통합 진입점

```bash
cat > monitor.sh <<'SH'
#!/usr/bin/env bash
# Chapter 10: combine previous health, resource and log modules.
run_monitor() {
  local pid result metrics
  pid=$(find_pid) || { echo '[ERROR] process missing'; return 1; }
  port_open || { echo '[ERROR] port missing'; return 1; }
  firewall_active || echo '[WARNING] firewall inactive or unverified'
  result=$(collect_resources) || { echo '[ERROR] resource collection failed'; return 1; }
  printf '%s\n' "$result"
  metrics=${result%%$'\n'*}
  append_log "$1" "$pid" "$metrics" || { echo '[ERROR] log write failed'; return 1; }
}
if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
  base=$(cd -- "$(dirname -- "$0")" && pwd) || exit 1
  source "$base/health.sh" || exit 1
  source "$base/resources.sh" || exit 1
  source "$base/log_writer.sh" || exit 1
  run_monitor /var/log/agent-app
fi
SH
```

source로 보조 함수를 읽는다. BASH_SOURCE 조건은 단위 시험에서 자동 실행을 막고, 실제 직접 실행 시에는 /var/log/agent-app에 기록한다. metrics는 첫 줄만 선택하여 로그 형식을 유지한다.

## 실습 10.3 — 정상/실패 통합 시험

```bash
cat > test_monitor_integration.sh <<'SH'
#!/usr/bin/env bash
set -eu
source ./monitor.sh
source ./log_writer.sh
work=$(mktemp -d); trap 'rm -rf -- "$work"' EXIT
find_pid() { echo 123; }
port_open() { return 0; }
firewall_active() { return 0; }
collect_resources() { echo 'CPU:20.00% MEM:10.00% DISK_USED:80%'; }
run_monitor "$work" >/dev/null
run_monitor "$work" >/dev/null
[[ $(wc -l < "$work/monitor.log") == 2 ]]; echo 'PASS append twice'
firewall_active() { return 1; }
[[ $(run_monitor "$work") == *'[WARNING]'* ]]; echo 'PASS warning continues'
port_open() { return 1; }
if run_monitor "$work"; then exit 1; fi
[[ $(wc -l < "$work/monitor.log") == 3 ]]; echo 'PASS port failure'
port_open() { return 0; }; find_pid() { return 1; }
if run_monitor "$work"; then exit 1; fi
[[ $(wc -l < "$work/monitor.log") == 3 ]]; echo 'PASS process failure'
find_pid() { echo 123; }; collect_resources() { return 1; }
if run_monitor "$work"; then exit 1; fi
[[ $(wc -l < "$work/monitor.log") == 3 ]]; echo 'PASS resource failure'
collect_resources() { echo 'CPU:20% MEM:10% DISK_USED:80%'; }
if run_monitor "$work/missing"; then exit 1; fi
echo 'PASS log failure'
SH
bash -n monitor.sh
bash -n test_monitor_integration.sh
bash test_monitor_integration.sh
sha256sum monitor.sh test_monitor_integration.sh health.sh resources.sh log_writer.sh
```

실제 결과(2026-12-12, 격리 Linux Bash 5.2.37): 6/6 PASS. 실제 임시 로그 파일에 두 줄 누적, 경고 후 기록, 포트 실패, 프로세스 실패, 측정 실패, 기록 경로 실패를 확인했다. 조회/자원/방화벽은 모의 함수이며 실제 cron은 아니다.
- monitor.sh: 42854c70fbf775dbc34c70f1caf8050573233f5621439dce214cc3b161ea2384
- test_monitor_integration.sh: 47f3aa38e7c0825d93e6209158852bdbc4ff84ecea0be3c096ab99e069a4e157
- health.sh: 51c69545420acf5f8cee118c0e4ca7a0a5d35864feb59432680985fe16bd3af5
- resources.sh: 65fb3833c650f907d1a4d0e25aa297080959a0bce0caeea38ef80009524f947d
- log_writer.sh: fd4cd581f694a2e4ed7bf3cf5659e0c488b6856770375e90d2972a68cadca251

## 실습 10.4 — 전용 VM 실제 등록 및 복구 (조건부)

제2~9장 실제 성공, 콘솔·백업 및 변경 권한이 선행 조건이다. 실제 사용자 VM에 적용할 때만 진행한다. sudo -n 실패 시 중단한다. 기존 bin 디렉터리, 기존 monitor.sh, 보조 파일을 확인한다.

```bash
sudo -n stat -c '%a %U %G %n' /srv/agent-app/bin/monitor.sh
sudo -n sha256sum /srv/agent-app/bin/monitor.sh
sudo -n -u agent-admin crontab -l
systemctl is-active cron
```

기존 monitor.sh가 제7장 지문과 다르면 중단한다. 보조 파일이 이미 존재해도 자동 덮어쓰기하지 않는다. 전용 VM의 백업 위치와 변경 대상 4개를 직접 확인하고, 승인 후에만 기존 monitor.sh를 백업하여 새 진입점과 보조 모듈을 install로 반영한다. 750 및 agent-dev:agent-core 유지. 운영 중인 cron이 있으면 교체 전에 추가된 실습 일정만 중지하여 파일 혼용을 피한다.

```bash
sudo -n -u agent-admin test -x /srv/agent-app/bin/monitor.sh
sudo -n -u agent-admin env APP_PATH=/srv/agent-app/agent-app-linux-x86 FIREWALL=ufw /srv/agent-app/bin/monitor.sh
```

x86/UFW는 예시이며 실제 앱 경로·방화벽을 맞춘다. 수동 실행 성공 후 기존 일정표 백업을 확보하고 sudo -n -u agent-admin crontab -e로 다음 한 줄만 추가한다. 중복이면 추가하지 않는다.

```cron
* * * * * APP_PATH=/srv/agent-app/agent-app-linux-x86 FIREWALL=ufw /srv/agent-app/bin/monitor.sh
```

cron의 출력/메일 정책은 VM의 기존 설정을 확인한다. 별도 무제한 로그 파일로 리다이렉션하지 않는다. 실제 PATH 및 도구 위치도 확인한다. 등록 직후와 1~2분 뒤 같은 명령으로 비교한다.

```bash
date -Is
sudo -n -u agent-admin crontab -l
sudo -n stat -c '%i %s %y %n' /var/log/agent-app/monitor.log
sudo -n tail -n 3 /var/log/agent-app/monitor.log
sudo -n journalctl -u cron -n 20 --no-pager
```

회전이 발생하면 .1 등 보관 파일도 확인한다. 실제 로그/시각·cron 실행 근거·stat/id를 기록한다. 실패 시 경로, cron 상태, 실행 계정, 앱 PID·포트·쓰기 권한을 대조한다. 종료 시 추가한 한 줄만 삭제하고 기존 일정은 보존한다. 모듈 복구는 사전 백업·변경 목록에 근거한다. 실제 1~2분 자동 누적과 권한은 아직 NOT_VERIFIED.

## 사용자 수행 기록

- [ ] 6개 시험 재현
- [ ] 실제 cron 자동 기록 전후 근거
- [ ] E05/E07/E11 직접 설명 및 시연
- [ ] 실제 사용자 환경·숙달 NOT_VERIFIED
