#!/bin/bash
# 선택 실행 도구: 화면 출력과 기존 종료 코드를 보존하면서 경고/오류를 시스템 로그에 전달한다.
# 기본 cron과 monitor.log 형식은 변경하지 않는다.
set -u
export PATH=/usr/sbin:/usr/bin:/sbin:/bin

run_monitor() {
  local script="$1" output rc line priority failed=0
  if output=$(/bin/bash "$script" 2>&1); then
    rc=0
  else
    rc=$?
  fi
  [[ -z "$output" ]] || printf '%s\n' "$output"
  # logger 사용 불가 시 콘솔 경고를 남기되 관제의 종료 코드를 바꾸지 않는다.
  while IFS= read -r line; do
    case "$line" in
      '[WARNING]'*) priority=user.warning ;;
      '[ERROR]'*) priority=user.err ;;
      *) continue ;;
    esac
    logger -t b41-monitor -p "$priority" -- "$line" || failed=1
  done <<< "$output"
  if (( rc != 0 )); then
    logger -t b41-monitor -p user.err -- "monitor.sh exit=$rc" || failed=1
  fi
  if (( failed != 0 )); then
    printf '[WARNING] Diagnostic forwarding failed; check system logging.\n' >&2
  fi
  return "$rc"
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
  if (( $# != 0 )); then
    printf 'Usage: bash bin/run-monitor-diagnostics.sh\n' >&2
    exit 2
  fi
  script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd) || exit 2
  run_monitor "$script_dir/monitor.sh"
fi
