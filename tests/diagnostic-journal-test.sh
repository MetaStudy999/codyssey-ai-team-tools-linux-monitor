#!/bin/bash
# KP10: 실제 logger → journal 전달만 GitHub의 일회용 Ubuntu 실행기에서 검증한다.
# 제공 앱, 실제 운영 로그, SSH, 방화벽, 계정 및 cron을 변경하지 않는다.
set -euo pipefail

if [[ "${GITHUB_ACTIONS:-}" != true || "${RUNNER_ENVIRONMENT:-}" != github-hosted ]]; then
  printf 'This test is reserved for disposable GitHub-hosted runners.\n' >&2
  exit 2
fi

cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
command -v logger >/dev/null
command -v journalctl >/dev/null
umask 077
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT

# 실제 앱 대신 고유한 식별자를 가진 가상의 경고·오류를 생성한다.
export B41_JOURNAL_MARKER="b41-kp10-${GITHUB_RUN_ID:?}-$$-$(date +%s)"
cat > "$work/fixture.sh" <<'FIXTURE'
printf '[WARNING] %s warning\n' "$B41_JOURNAL_MARKER"
printf '[ERROR] %s error\n' "$B41_JOURNAL_MARKER" >&2
exit 1
FIXTURE

# shellcheck source=bin/run-monitor-diagnostics.sh
source bin/run-monitor-diagnostics.sh

rc=0
run_monitor "$work/fixture.sh" > "$work/console" 2>&1 || rc=$?
[[ "$rc" == 1 ]]
grep -Fq "[WARNING] $B41_JOURNAL_MARKER warning" "$work/console"
grep -Fq "[ERROR] $B41_JOURNAL_MARKER error" "$work/console"
if grep -Fq 'Diagnostic forwarding failed' "$work/console"; then
  printf 'FAIL logger forwarding reported an error\n' >&2
  exit 1
fi
printf 'PASS actual logger invoked; monitor exit 1 preserved\n'

# Journal 반영 지연은 최대 10초만 기다린다. 고유 식별자만 검색한다.
# sudo 권한은 임시 GitHub 실행기의 journal 읽기 용도로만 사용한다.
for ((attempt=1; attempt<=10; attempt++)); do
  sudo -n journalctl -q --no-pager -t b41-monitor --since '2 minutes ago' -o cat > "$work/journal"
  if grep -Fxq "[WARNING] $B41_JOURNAL_MARKER warning" "$work/journal" &&
     grep -Fxq "[ERROR] $B41_JOURNAL_MARKER error" "$work/journal"; then
    printf 'PASS actual journal contains the unique warning and error\n'
    exit 0
  fi
  sleep 1
done
printf 'FAIL unique diagnostic messages not found in journal\n' >&2
exit 1
