#!/bin/bash
# 새 도구는 임시 파일과 모의 시스템 로그로만 확인한다. 실제 시스템 설정을 변경하지 않는다.
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT

env -i PATH=/usr/bin:/bin bash bin/check-config.sh
env -i PATH=/usr/bin:/bin AGENT_HOME=/tmp/b41-example bash bin/check-config.sh
printf 'PASS default and alternate absolute AGENT_HOME contract\n'

for pair in AGENT_PORT=9999 AGENT_LOG_DIR=/tmp/other AGENT_KEY_PATH=/tmp/secret.key AGENT_UPLOAD_DIR=/tmp/other AGENT_HOME=relative CPU_LIMIT=99 MEM_LIMIT=99 DISK_LIMIT=99; do
  rc=0
  env -i PATH=/usr/bin:/bin "$pair" bash bin/check-config.sh > "$work/out" 2>&1 || rc=$?
  [[ "$rc" == 2 ]]
  grep -q '^\[ERROR\]' "$work/out"
done
printf 'PASS contradictory settings rejected\n'

# shellcheck source=bin/run-monitor-diagnostics.sh
source bin/run-monitor-diagnostics.sh
logger() { printf '%s\n' "$*" >> "$work/events"; }
printf '%s\n' 'printf "[OK] sample\\n[WARNING] limit\\n"' 'exit 0' > "$work/warn.sh"
run_monitor "$work/warn.sh" > "$work/out"
grep -Fx '[OK] sample' "$work/out"
grep -Fq -- '-p user.warning -- [WARNING] limit' "$work/events"
printf 'PASS warning forwarding and success status (fixture)\n'

printf '%s\n' 'printf "[ERROR] app missing\\n" >&2' 'exit 1' > "$work/error.sh"
rc=0
run_monitor "$work/error.sh" > "$work/out" || rc=$?
[[ "$rc" == 1 ]]
grep -Fq -- '-p user.err -- [ERROR] app missing' "$work/events"
grep -Fq 'monitor.sh exit=1' "$work/events"
printf 'PASS failure forwarding and exit 1 preserved (fixture)\n'

printf '%s\n' 'exit 2' > "$work/measure.sh"
rc=0
run_monitor "$work/measure.sh" > "$work/out" || rc=$?
[[ "$rc" == 2 ]]
grep -Fq 'monitor.sh exit=2' "$work/events"
printf 'PASS measurement failure exit 2 preserved (fixture)\n'

logger() { return 1; }
rc=0
run_monitor "$work/error.sh" > "$work/out" 2>&1 || rc=$?
[[ "$rc" == 1 ]]
grep -Fq 'Diagnostic forwarding failed' "$work/out"
printf 'PASS unavailable logger does not mask monitor failure (fixture)\n'
