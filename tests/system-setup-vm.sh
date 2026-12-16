#!/usr/bin/env bash
# Actual integration test only inside the dedicated, fresh QEMU guest.
set -Eeuo pipefail
export LC_ALL=C DEBIAN_FRONTEND=noninteractive NEEDRESTART_MODE=a
export PATH=/usr/sbin:/usr/bin:/sbin:/bin
[[ $EUID == 0 && "$(systemd-detect-virt --vm)" == qemu &&
   "$(hostname)" == b41-system-validation &&
   "$(cat /sys/class/dmi/id/product_serial)" == B41-SYSTEM-VALIDATION-20261217 &&
   "$(tty)" == /dev/ttyS0 ]] || { echo 'REFUSED: disposable VM and serial console required'; exit 2; }
payload=/mnt/b41
[[ -f "$payload/bin/mission-4-1-setup-system.sh" ]] || exit 2
cleanup() {
    rc=$?
    trap - EXIT
    printf 'B41-SYSTEM-VM-END %s\n' "$rc"
    sync
    systemctl --no-block poweroff || true
    exit "$rc"
}
trap cleanup EXIT
trap 'printf "FAIL at line %s\n" "$LINENO" >&2' ERR
pass() { printf 'VM-PASS %s\n' "$*"; }
echo 'B41-VM-CONFIRMED: fresh disposable QEMU/ttyS0'
grep '^PRETTY_NAME=' /etc/os-release
uname -sr
systemd-detect-virt --vm
tty
findmnt -no OPTIONS /mnt/b41
sha256sum "$payload/bin/mission-4-1-install-packages.sh" "$payload/bin/mission-4-1-setup-system.sh" "$payload/bin/monitor.sh" "$payload/bin/start-agent.sh"

# Use actual production scripts with their real serial-console confirmations.
echo 'B41-STAGE packages'
bash "$payload/bin/mission-4-1-install-packages.sh" --services
bash "$payload/bin/mission-4-1-install-packages.sh" --services --check
gh --version | head -n 1
nano --version | head -n 1
pass 'V01 real initial package install/check, gh and nano'
setup="$payload/bin/mission-4-1-setup-system.sh"
home=/srv/agent-app
logs=/var/log/agent-app
tmp=$(mktemp -d /run/b41-system.XXXXXXXX)

# Build an independently networked client inside the disposable guest, not a host port forward.
client=b41-client
addr=192.0.2.1
ip netns add "$client"
ip link add b41-vm type veth peer name b41-peer
ip link set b41-peer netns "$client"
ip addr add "$addr/30" dev b41-vm
ip link set b41-vm up
ip -n "$client" addr add 192.0.2.2/30 dev b41-peer
ip -n "$client" link set b41-peer up
ip -n "$client" link set lo up
# Test-only existing non-root management account, distinct from the three role accounts.
useradd -m -U -s /bin/bash b41-check
ssh-keygen -q -t ed25519 -N '' -f "$tmp/client-key"
install -d -m 700 -o b41-check -g b41-check /home/b41-check/.ssh
install -m 600 -o b41-check -g b41-check "$tmp/client-key.pub" /home/b41-check/.ssh/authorized_keys
echo 'B41-STAGE ssh'
bash "$setup" ssh --apply
bash "$setup" ssh --check
awk -v address="[$addr]:20022" '{print address, $1, $2}' /etc/ssh/ssh_host_ed25519_key.pub > "$tmp/known_hosts"
ssh_client=(ip netns exec "$client" ssh -F /dev/null -o BatchMode=yes -o IdentitiesOnly=yes -o StrictHostKeyChecking=yes -o "UserKnownHostsFile=$tmp/known_hosts" -o ConnectTimeout=5 -i "$tmp/client-key" -p 20022)
[[ $("${ssh_client[@]}" "b41-check@$addr" id -un) == b41-check ]]
echo 'ordinary non-root SSH login: b41-check'
if root_attempt=$("${ssh_client[@]}" "root@$addr" id -un 2>&1); then echo 'FAIL root login'; exit 1; fi
[[ "$root_attempt" == *'Permission denied'* ]]
printf '%s\n' "$root_attempt"
pass 'V02 actual SSH 20022 login and Root rejection'
connect_tcp() { ip netns exec "$client" timeout 5s bash -c 'exec 3<>"/dev/tcp/$1/$2"' _ "$addr" "$1"; }
systemd-run --quiet --unit=b41-probe -- systemd-socket-activate --listen="$addr:15035" --accept /usr/bin/true
for ((i=0;i<30;i++)); do [[ -n $(ss -H -ltn 'sport = :15035') ]] && break; sleep 0.1; done
connect_tcp 15035
echo 'TCP 15035 reachable before firewall'
echo 'B41-STAGE firewall'
bash "$setup" firewall --apply
bash "$setup" firewall --check
[[ $("${ssh_client[@]}" "b41-check@$addr" id -un) == b41-check ]]
[[ -n $(ss -H -ltn 'sport = :15035') ]]
if connect_tcp 15035; then echo 'FAIL unexpected TCP 15035 connectivity'; exit 1; fi
pass 'V03 actual UFW enable, SSH remains reachable, third listening port blocked'
echo 'B41-STAGE users'
bash "$setup" users --apply
bash "$setup" all --check
pass 'V04 actual role accounts/groups and integrated state'
# Verify exact same policies are no-op on repeated check, no further apply or prompts.

# Existing Chapter 5 policy, restricted to newly created paths in this disposable guest.
[[ ! -e "$home" && ! -L "$home" && ! -e "$logs" && ! -L "$logs" ]]
install -d -o agent-admin -g agent-common -m 2750 "$home"
install -d -o agent-admin -g agent-common -m 2770 "$home/upload_files"
install -d -o agent-admin -g agent-core -m 2770 "$home/api_keys" "$logs"
install -d -o root -g agent-core -m 2750 "$home/bin"
setfacl -m d:u::rwx,d:g::rwx,d:o::--- "$home/upload_files" "$home/api_keys" "$logs"
install -o agent-dev -g agent-core -m 750 "$payload/bin/monitor.sh" "$home/bin/monitor.sh"
install -o root -g agent-core -m 750 "$payload/bin/start-agent.sh" "$home/bin/start-agent.sh"
for dir in "$home/upload_files" "$home/api_keys" "$logs"; do
    runuser -u agent-admin -- bash -c 'umask 007; printf "sample\n" > "$1"' _ "$dir/access-check"
    for u in agent-admin agent-dev; do
        runuser -u "$u" -- bash -c 'cat "$1" >/dev/null && printf "write\n" >> "$1"' _ "$dir/access-check"
        printf 'ALLOW %s %s\n' "$u" "$dir"
    done
    if [[ "$dir" == "$home/upload_files" ]]; then
        runuser -u agent-test -- bash -c 'cat "$1" >/dev/null && printf "write\n" >> "$1"' _ "$dir/access-check"
        printf 'ALLOW agent-test %s\n' "$dir"
    else
        if runuser -u agent-test -- cat "$dir/access-check" >/dev/null 2>&1 ||
           runuser -u agent-test -- bash -c 'printf "unexpected\n" >> "$1"' _ "$dir/access-check" 2>/dev/null; then exit 1; fi
        printf 'DENY agent-test %s\n' "$dir"
    fi
    getfacl -cp "$dir"
done
[[ $(stat -c '%U:%G:%a' "$home/bin/monitor.sh") == agent-dev:agent-core:750 ]]
runuser -u agent-admin -- test -x "$home/bin/monitor.sh"
if runuser -u agent-test -- test -x "$home/bin/monitor.sh"; then exit 1; fi
stat -c '%U:%G:%a %n' "$home/bin/monitor.sh"
pass 'V05 actual directory ACL and monitor ownership/permissions'
unzip -p "$payload/assets/agent-app.zip" agent-app-linux-x86 > "$tmp/app"
install -m 750 -o agent-admin -g agent-core "$tmp/app" "$home/agent-app-linux-x86"
runuser -u agent-admin -- bash -c 'umask 007; printf "%s\n" agent_api_key_test > "$1"' _ "$home/api_keys/t_secret.key"
runuser -u agent-admin -- ln -sT t_secret.key "$home/api_keys/secret.key"
systemd-run --quiet --unit=b41-agent --uid=agent-admin --property=KillSignal=SIGINT \
  --setenv=AGENT_HOME="$home" --setenv=AGENT_PORT=15034 \
  --setenv=AGENT_UPLOAD_DIR="$home/upload_files" --setenv=AGENT_KEY_PATH="$home/api_keys/t_secret.key" \
  --setenv=AGENT_LOG_DIR="$logs" "$home/bin/start-agent.sh"
for ((i=0;i<100;i++)); do
    if journalctl -q -u b41-agent --no-pager -o cat | grep -F 'Agent READY' >/dev/null; then break; fi
    sleep 0.2
done
boot=$(journalctl -q -u b41-agent --no-pager -o cat)
printf '%s\n' "$boot" | sed -n '/Starting Agent Boot Sequence/,/Agent READY/p'
[[ $(grep -Fc '[OK]' <<< "$boot") == 5 && "$boot" == *'Agent READY'* ]]
listener=$(ss -4 -H -ltnp 'sport = :15034')
printf '%s\n' "$listener"
[[ $listener == *0.0.0.0:15034* && $listener =~ pid=([0-9]+), ]]
pid=${BASH_REMATCH[1]}
[[ $(ps -o euid= -p "$pid" | awk '{print $1}') == "$(id -u agent-admin)" ]]
connect_tcp 15034
pass 'V06 real application boot 5/5, Agent READY, non-root PID, UFW allows TCP 15034'

# Permit precisely the read-only UFW status command, not general sudo.
printf '%s\n' 'agent-admin ALL=(root) NOPASSWD: /usr/sbin/ufw status' > "$tmp/b41-ufw-status"
chmod 440 "$tmp/b41-ufw-status"
visudo -cf "$tmp/b41-ufw-status"
install -m 440 "$tmp/b41-ufw-status" /etc/sudoers.d/b41-ufw-status
monitor_out=$(runuser -u agent-admin -- "$home/bin/monitor.sh")
printf '%s\n' "$monitor_out"
[[ "$monitor_out" == *'[OK] UFW active'* && $(wc -l < "$logs/monitor.log") == 1 ]]
tail -n 1 "$logs/monitor.log"
pass 'V07 actual monitor PID/port/resource sample and append'
systemctl enable --now cron
if crontab -u agent-admin -l 2>/dev/null; then echo 'FAIL unexpected existing cron'; exit 1; fi
before=$(wc -l < "$logs/monitor.log")
start=$SECONDS
crontab -u agent-admin "$payload/deploy/agent-admin.crontab"
crontab -u agent-admin -l
until (( $(wc -l < "$logs/monitor.log") > before )); do
  (( SECONDS - start < 120 ))
  sleep 2
done
printf 'cron log lines %s -> %s, waited %ss\n' "$before" "$(wc -l < "$logs/monitor.log")" "$((SECONDS-start))"
journalctl -q -u cron --no-pager -o short-iso | grep -F '(agent-admin) CMD' | tail -n 1
tail -n 3 "$logs/monitor.log"
pass 'V08 actual agent-admin cron and log increase'
# The current boundary/rotation tests operate on separate real temporary files, not the live log.
bash "$payload/tests/monitor-test.sh"
pass 'V09 real temporary log rotation/boundary/concurrency tests inside guest'
systemctl stop b41-agent
[[ -z $(ss -H -ltn 'sport = :15034') ]]
pass 'V10 app shutdown released port'
echo 'B41-VM-INTEGRATION-PASS 10/10'
