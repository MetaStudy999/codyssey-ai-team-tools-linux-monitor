#!/bin/bash
# Real x86/ARM agent and monitor in a disposable filesystem and network.
set -euo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT

case "$(uname -m)" in
  x86_64) app=agent-app-linux-x86 ;;
  aarch64|arm64) app=agent-app-linux-arm64 ;;
  *) printf 'Unsupported architecture\n' >&2; exit 1 ;;
esac

install -d -m 750 "$work/app/bin" "$work/app/api_keys" "$work/app/upload_files" "$work/spool/crontabs"
install -d -m 2770 "$work/log"
install -m 750 "$repo/bin/monitor.sh" "$work/app/bin/monitor.sh"
unzip -p "$repo/assets/agent-app.zip" "$app" > "$work/app/$app"
chmod 750 "$work/app/$app"
# The supplied binary looks for secret.key inside AGENT_KEY_PATH.
printf '%s\n' agent_api_key_test > "$work/app/api_keys/secret.key"
chmod 660 "$work/app/api_keys/secret.key"
printf '%s\n' 'agent-admin:x:1001:1001:Agent Admin:/srv/agent-app:/bin/bash' > "$work/passwd"
printf '%s\n' 'agent-core:x:1001:agent-admin' > "$work/group"

bwrap --unshare-user --unshare-net --unshare-pid --unshare-ipc --unshare-uts \
  --die-with-parent --new-session --uid 1001 --gid 1001 --clearenv \
  --ro-bind /usr /usr --symlink usr/bin /bin --symlink usr/sbin /sbin \
  --symlink usr/lib /lib --symlink usr/lib64 /lib64 --dev /dev --proc /proc --tmpfs /tmp \
  --ro-bind /etc/alternatives /etc/alternatives \
  --ro-bind "$work/passwd" /etc/passwd --ro-bind "$work/group" /etc/group \
  --bind "$work/app" /srv/agent-app --bind "$work/log" /var/log/agent-app \
  --bind "$work/spool" /var/spool/cron --ro-bind "$repo/deploy/agent-admin.crontab" /agent-admin.crontab \
  --setenv LC_ALL C --setenv PATH /usr/sbin:/usr/bin:/sbin:/bin \
  --setenv HOME /srv/agent-app --setenv AGENT_HOME /srv/agent-app --setenv AGENT_PORT 15034 \
  --setenv AGENT_UPLOAD_DIR /srv/agent-app/upload_files \
  --setenv AGENT_KEY_PATH /srv/agent-app/api_keys \
  --setenv AGENT_LOG_DIR /var/log/agent-app --chdir /srv/agent-app \
  -- /bin/bash -euo pipefail -s -- "/srv/agent-app/$app" <<'ISOLATED'
    app=$1
    monitor=$AGENT_HOME/bin/monitor.sh
    log=$AGENT_LOG_DIR/monitor.log
    app_pid=
    stop_app() {
      [[ -n $app_pid ]] || return 0
      kill -TERM "$app_pid" 2>/dev/null || true
      wait "$app_pid" 2>/dev/null || true
      app_pid=
    }
    trap stop_app EXIT
    start_app() {
      local attempt
      "$@" > /tmp/boot.log 2>&1 &
      app_pid=$!
      for ((attempt=0; attempt<40; attempt++)); do
        if grep -q "Agent READY" /tmp/boot.log || ! kill -0 "$app_pid" 2>/dev/null; then break; fi
        sleep 0.25
      done
      cat /tmp/boot.log
      grep -q "Agent READY" /tmp/boot.log
    }
    start_app "$app"
    [[ $EUID == 1001 && $(id -un) == agent-admin ]]
    [[ $(grep -c "\[OK\]" /tmp/boot.log) == 5 ]]
    for ((attempt=0; attempt<20; attempt++)); do
      listener=$(ss -4 -H -ltnp "sport = :15034")
      if [[ -n $listener ]]; then break; fi
      sleep 0.1
    done
    printf '%s\n' "$listener"
    [[ $listener == *0.0.0.0:15034* && $listener =~ pid=([0-9]+), ]]
    listener_pid=${BASH_REMATCH[1]}
    [[ $(readlink "/proc/$listener_pid/exe") == "$app" ]]
    printf "PASS real app boot and listener\n"

    "$monitor"
    "$monitor"
    pattern="^\[[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}:[0-9]{2}\] PID:$listener_pid CPU:[0-9]+\.[0-9]{2}% MEM:[0-9]+\.[0-9]{2}% DISK_USED:[0-9]+%$"
    [[ $(grep -Ec "$pattern" "$log") == 2 && $(wc -l < "$log") == 2 ]]
    stat -c "%U:%G %a %n" "$monitor" "$log"
    printf "PASS real monitor and two appended records\n"

    stop_app
    rc=0
    "$monitor" || rc=$?
    [[ $rc == 1 && $(wc -l < "$log") == 2 ]]
    printf "PASS real missing-process exit 1 without an extra record\n"

    # The app keeps the same PID view but listens in a separate, disposable network.
    start_app unshare --user --map-current-user --net -- "$app"
    rc=0
    output=$("$monitor" 2>&1) || rc=$?
    printf '%s\n' "$output"
    [[ $rc == 1 && $output == *"[OK] Agent process found"* &&
       $output == *"[ERROR] Agent does not own 0.0.0.0:15034 LISTEN"* &&
       $(wc -l < "$log") == 2 ]]
    printf "PASS real missing-listener exit 1 without an extra record\n"
    stop_app

    crontab -n /agent-admin.crontab
    [[ -z $(find /var/spool/cron -type f -print -quit) ]]
    printf "PASS crontab syntax (isolated spool, no job installed)\n"
ISOLATED
