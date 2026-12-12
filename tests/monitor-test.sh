#!/bin/bash
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
# shellcheck source=bin/monitor.sh
source bin/monitor.sh
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT

# Use known listener rows to exercise exact address, protocol table, port and PID matching.
listeners=$'LISTEN 0 128 127.0.0.1:15034 0.0.0.0:* users:(("app",pid=42,fd=3))\nLISTEN 0 128 0.0.0.0:15034 0.0.0.0:* users:(("app",pid=420,fd=3))'
[[ $(find_listener_pid "$listeners" $'42\n420') == 420 ]]
if find_listener_pid "$listeners" 42; then exit 1; fi
printf 'PASS listener address and PID matching (fixture)\n'

for limits in 'CPU 20 20.001' 'MEM 10 10.001' 'DISK_USED 80 81'; do
  read -r label limit over <<< "$limits"
  [[ -z $(warn_if_over "$label" "$limit" "$limit") ]]
  [[ $(warn_if_over "$label" "$over" "$limit") == "[WARNING] $label $over% > $limit%" ]]
done
printf 'PASS threshold equality and strict exceedance (fixture)\n'

(
  sudo() { printf '%s\n' 'Status: inactive'; }
  [[ $(firewall_state) == INACTIVE ]]
  sudo() { printf '%s\n' 'Status: active'; }
  [[ $(firewall_state) == ACTIVE ]]
  sudo() { return 1; }
  [[ $(firewall_state) == UNKNOWN ]]
)
printf 'PASS UFW active, inactive and unavailable parsing (fixture)\n'

record='[2026-12-12 13:00:00] PID:420 CPU:20.00% MEM:10.00% DISK_USED:80%'
append_log "$work" "$record"
append_log "$work" "$record"
[[ $(grep -Fxc "$record" "$work/monitor.log") == 2 ]]
[[ $(stat -c %a "$work/monitor.log") == 660 ]]
printf 'PASS append and permissions (real temporary files)\n'

# Sparse files reach the production byte boundary without writing 100 MB of fixtures.
log="$work/monitor.log"
truncate -s "$((10000000 - ${#record} - 1))" "$log"
append_log "$work" "$record"
[[ $(stat -c %s "$log") == 10000000 && ! -e "$log.1" ]]
append_log "$work" "$record"
[[ $(stat -c %s "$log.1") == 10000000 && $(cat "$log") == "$record" ]]
printf 'PASS exact 10 MB boundary and rotation (real temporary files)\n'

for ((i=0; i<10; i++)); do
  truncate -s 10000000 "$log"
  append_log "$work" "$record"
done
[[ $(find "$work" -maxdepth 1 -type f -name 'monitor.log*' | wc -l) == 10 ]]
[[ ! -e "$log.10" ]]
printf 'PASS ten-file retention (real temporary files)\n'

mkdir "$work/concurrent"
append_log "$work/concurrent" "$record" & first=$!
append_log "$work/concurrent" "$record" & second=$!
wait "$first"
wait "$second"
[[ $(grep -Fxc "$record" "$work/concurrent/monitor.log") == 2 ]]
printf 'PASS simultaneous append (real temporary files)\n'

mkdir "$work/link"
ln -s "$log" "$work/link/monitor.log"
if append_log "$work/link" 'must not follow the link'; then exit 1; fi
[[ $(cat "$log") == "$record" ]]
printf 'PASS log symlink refused (real temporary files)\n'
