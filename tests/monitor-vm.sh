#!/bin/bash
# Run from the console of the disposable B4-1 Ubuntu test VM.
# The variables in shell snippets are positional parameters of the child Bash.
# shellcheck disable=SC2016
set -Eeuo pipefail
export LC_ALL=C
trap 'printf "FAIL VM test at line %s\n" "$LINENO" >&2' ERR

if [[ $EUID != 0 || $(systemd-detect-virt --vm) != qemu ||
      $(hostname) != b41-disposable-lab ||
      $(cat /sys/class/dmi/id/product_serial) != B41-DISPOSABLE-20261212 ]]; then
  printf 'This test requires the disposable B4-1 QEMU guest.\n' >&2
  exit 2
fi
payload=${1:?Pass the read-only VM test payload path}
home=/srv/agent-app
log_dir=/var/log/agent-app
log="$log_dir/monitor.log"
monitor="$home/bin/monitor.sh"
launcher="$home/bin/start-agent.sh"
client=b41-client
guest_ip=192.0.2.1
tmp=$(mktemp -d /run/b41-verify.XXXXXXXX)

connect_tcp() {
  ip netns exec "$client" timeout 5s bash -c 'exec 3<>"/dev/tcp/$1/$2"' _ "$guest_ip" "$1"
}

printf 'VM START %s\n' "$(date -u +%FT%TZ)"
grep '^PRETTY_NAME=' /etc/os-release
uname -sr
dpkg-query -W -f='${Package} ${Version}\n' acl cron openssh-server ufw
sha256sum "$payload/bin/"*.sh "$payload/deploy/agent-admin.crontab"

groupadd agent-common
groupadd agent-core
useradd -m -s /bin/bash -G agent-common,agent-core agent-admin
useradd -m -s /bin/bash -G agent-common,agent-core agent-dev
useradd -m -s /bin/bash -G agent-common agent-test
[[ $(getent group agent-common | cut -d: -f4) == agent-admin,agent-dev,agent-test ]]
[[ $(getent group agent-core | cut -d: -f4) == agent-admin,agent-dev ]]
for user in agent-admin agent-dev agent-test; do id "$user"; done
printf 'PASS T04/E03 account and group membership\n'

install -d -o agent-admin -g agent-common -m 2750 "$home"
install -d -o agent-admin -g agent-common -m 2770 "$home/upload_files"
install -d -o agent-admin -g agent-core -m 2770 "$home/api_keys" "$log_dir"
install -d -o root -g agent-core -m 2750 "$home/bin"
setfacl -m d:u::rwx,d:g::rwx,d:o::--- "$home/upload_files" "$home/api_keys" "$log_dir"
install -o agent-dev -g agent-core -m 750 "$payload/bin/monitor.sh" "$monitor"
install -o root -g agent-core -m 750 "$payload/bin/start-agent.sh" "$launcher"

for dir in "$home/upload_files" "$home/api_keys" "$log_dir"; do
  runuser -u agent-admin -- bash -c 'printf "acl sample\n" > "$1"' _ "$dir/access-check"
  for user in agent-admin agent-dev; do
    runuser -u "$user" -- bash -c 'cat "$1" >/dev/null && printf "write\n" >> "$1"' _ "$dir/access-check"
    printf 'ALLOW %s read/write %s\n' "$user" "$dir"
  done
  if [[ "$dir" == "$home/upload_files" ]]; then
    runuser -u agent-test -- bash -c 'cat "$1" >/dev/null && printf "write\n" >> "$1"' _ "$dir/access-check"
    printf 'ALLOW agent-test read/write %s\n' "$dir"
  else
    if runuser -u agent-test -- cat "$dir/access-check" >/dev/null 2>&1 ||
       runuser -u agent-test -- bash -c 'printf "unexpected\n" >> "$1"' _ "$dir/access-check" 2>/dev/null; then
      printf 'FAIL agent-test gained private directory access\n' >&2
      exit 1
    fi
    printf 'DENY agent-test read/write %s\n' "$dir"
  fi
  getfacl -cp "$dir"
done
printf 'PASS T04/E14 actual directory ACL checks\n'

[[ $(stat -c '%U:%G:%a' "$monitor") == agent-dev:agent-core:750 ]]
runuser -u agent-admin -- test -x "$monitor"
if runuser -u agent-test -- test -x "$monitor"; then exit 1; fi
stat -c '%U:%G:%a %n' "$monitor"
printf 'PASS T06/E11 actual script owner, group and execution permissions\n'

unzip -p "$payload/assets/agent-app.zip" agent-app-linux-x86 > "$tmp/agent-app-linux-x86"
install -m 750 -o agent-admin -g agent-core "$tmp/agent-app-linux-x86" "$home/agent-app-linux-x86"
runuser -u agent-admin -- bash -c 'umask 007; printf "%s\n" agent_api_key_test > "$1"' _ "$home/api_keys/t_secret.key"
status=0
alias_diagnostic=$(runuser -u agent-admin -- "$launcher" 2>&1) || status=$?
[[ $status == 2 && $alias_diagnostic == *'relative link to t_secret.key'* ]]
printf '%s\n' "$alias_diagnostic"
printf 'PASS T05 launcher refuses missing compatibility link\n'
runuser -u agent-admin -- ln -sT t_secret.key "$home/api_keys/secret.key"

systemd-run --quiet --unit=b41-agent --uid=agent-admin --property=KillSignal=SIGINT \
  --setenv=AGENT_HOME="$home" --setenv=AGENT_PORT=15034 \
  --setenv=AGENT_UPLOAD_DIR="$home/upload_files" --setenv=AGENT_KEY_PATH="$home/api_keys/t_secret.key" \
  --setenv=AGENT_LOG_DIR="$log_dir" "$launcher"
for ((attempt=0; attempt<50; attempt++)); do
  if journalctl -q -u b41-agent --no-pager -o cat | grep -F 'Agent READY' >/dev/null; then break; fi
  sleep 0.2
done
boot=$(journalctl -q -u b41-agent --no-pager -o cat)
printf '%s\n' "$boot" | sed -n '/Starting Agent Boot Sequence/,/Agent READY/p'
[[ $(grep -Fc '[OK]' <<< "$boot") == 5 && $boot == *'Agent READY'* ]]
listener=$(ss -4 -H -ltnp 'sport = :15034')
printf '%s\n' "$listener"
[[ $listener == *0.0.0.0:15034* && $listener =~ pid=([0-9]+), ]]
app_pid=${BASH_REMATCH[1]}
[[ $(ps -o euid= -p "$app_pid" | awk '{ print $1 }') == "$(id -u agent-admin)" ]]
[[ $(readlink -f "$home/api_keys/secret.key") == "$home/api_keys/t_secret.key" ]]
printf 'PASS T05/E04 official key-file input via launcher and TCP 15034\n'

printf '%s\n' 'agent-admin ALL=(root) NOPASSWD: /usr/sbin/ufw status' > "$tmp/b41-ufw-status"
chmod 440 "$tmp/b41-ufw-status"
visudo -cf "$tmp/b41-ufw-status"
install -m 440 "$tmp/b41-ufw-status" /etc/sudoers.d/b41-ufw-status
ufw status
inactive_output=$(runuser -u agent-admin -- "$monitor")
printf '%s\n' "$inactive_output"
[[ $inactive_output == *'[WARNING] UFW inactive'* && $(wc -l < "$log") == 1 ]]
printf 'PASS T08/E15 actual inactive UFW warned and appended a record\n'

ip netns add "$client"
ip link add b41-server type veth peer name b41-peer
ip link set b41-peer netns "$client"
ip address add "$guest_ip/30" dev b41-server
ip link set b41-server up
ip -n "$client" address add 192.0.2.2/30 dev b41-peer
ip -n "$client" link set b41-peer up
ip -n "$client" link set lo up

printf 'Port 20022\nPermitRootLogin no\n' > /etc/ssh/sshd_config.d/00-b41-lab.conf
install -d -m 755 /run/sshd
sshd -t
effective=$(sshd -T -C user=root,host=b41-client,addr=192.0.2.2 | grep -E '^(port|permitrootlogin) ')
printf '%s\n' "$effective"
[[ $effective == *'permitrootlogin no'* && $(awk '$1=="port" { print $2 }' <<< "$effective") == 20022 ]]
systemctl disable --now ssh.socket
systemctl restart ssh.service
ss -ltnp 'sport = :20022'
[[ -n $(ss -H -ltn 'sport = :20022') && -z $(ss -H -ltn 'sport = :22') ]]

ssh-keygen -q -t ed25519 -N '' -f "$tmp/client-key"
install -d -m 700 -o agent-admin -g agent-admin /home/agent-admin/.ssh
install -m 600 -o agent-admin -g agent-admin "$tmp/client-key.pub" /home/agent-admin/.ssh/authorized_keys
awk -v address="[$guest_ip]:20022" '{ print address, $1, $2 }' /etc/ssh/ssh_host_ed25519_key.pub > "$tmp/known_hosts"
ssh_command=(ip netns exec "$client" ssh -F /dev/null -o BatchMode=yes -o IdentitiesOnly=yes
             -o StrictHostKeyChecking=yes -o "UserKnownHostsFile=$tmp/known_hosts" -o ConnectTimeout=5
             -i "$tmp/client-key" -p 20022)
[[ $("${ssh_command[@]}" "agent-admin@$guest_ip" id -un) == agent-admin ]]
if root_attempt=$("${ssh_command[@]}" "root@$guest_ip" id -un 2>&1); then exit 1; fi
[[ $root_attempt == *'Permission denied'* ]]
printf '%s\n' "$root_attempt"
printf 'PASS T02/E01 SSH 20022 non-root success and root denied\n'

systemd-run --quiet --unit=b41-denied-probe -- systemd-socket-activate --listen="$guest_ip:15035" --accept /usr/bin/true
for ((attempt=0; attempt<20; attempt++)); do
  if [[ -n $(ss -H -ltn 'sport = :15035') ]]; then break; fi
  sleep 0.1
done
connect_tcp 15035
printf 'TCP 15035 reachable before UFW\n'
ufw default deny incoming
ufw default allow outgoing
ufw allow 20022/tcp
ufw allow 15034/tcp
ufw --force enable
rules=$(ufw status verbose)
printf '%s\n' "$rules"
[[ $rules == *'Status: active'* && $rules == *'deny (incoming)'* ]]
[[ $(awk '/ALLOW IN/ { print $1 }' <<< "$rules" | sort -u | paste -sd, -) == 15034/tcp,20022/tcp ]]
[[ $("${ssh_command[@]}" "agent-admin@$guest_ip" id -un) == agent-admin ]]
connect_tcp 15034
if connect_tcp 15035; then exit 1; fi
ss -ltn 'sport = :15035'
[[ -n $(ss -H -ltn 'sport = :15035') ]]
printf 'PASS T03/E02 UFW permits SSH and app, denies a reachable third TCP port\n'

# Set bounded resource loads in the disposable guest and leave at least 512 MB free.
read -r used available < <(df -Pk / | awk 'NR==2 { print $3, $4 }')
disk_kib=$(( (used + available) * 83 / 100 - used ))
if (( disk_kib > 0 )); then
  (( available - disk_kib > 524288 ))
  fallocate -l "${disk_kib}K" /var/tmp/b41-resource-test
fi
dd if=/dev/zero of=/dev/shm/b41-resource-test bs=1M count=256 status=none
timeout 8s bash -c 'while :; do :; done' & first_load=$!
timeout 8s bash -c 'while :; do :; done' & second_load=$!
active_output=$(runuser -u agent-admin -- "$monitor")
printf '%s\n' "$active_output"
wait "$first_load" || true
wait "$second_load" || true
rm -f -- /var/tmp/b41-resource-test /dev/shm/b41-resource-test
[[ $active_output == *'[OK] UFW active'* && $active_output == *'[WARNING] CPU '* &&
   $active_output == *'[WARNING] MEM '* && $active_output == *'[WARNING] DISK_USED '* ]]
[[ $(wc -l < "$log") == 2 ]]
printf 'PASS T08/E15 actual CPU, memory and disk exceedances each warned and appended\n'

systemctl enable --now cron
if crontab -u agent-admin -l 2>/dev/null; then exit 1; fi
before=$(wc -l < "$log")
started_at=$(date -u +%FT%TZ)
start=$SECONDS
crontab -u agent-admin "$payload/deploy/agent-admin.crontab"
crontab -u agent-admin -l
until (( $(wc -l < "$log") > before )); do
  (( SECONDS - start < 120 ))
  sleep 2
done
elapsed=$((SECONDS - start))
format="^\[[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}:[0-9]{2}\] PID:$app_pid CPU:[0-9]+\.[0-9]{2}% MEM:[0-9]+\.[0-9]{2}% DISK_USED:[0-9]+%$"
[[ $(tail -n 1 "$log") =~ $format && $elapsed -le 120 ]]
printf 'cron started %s, lines %s -> %s, wait %s seconds\n' "$started_at" "$before" "$(wc -l < "$log")" "$elapsed"
journalctl -q -u cron --no-pager -o short-iso | grep -F '(agent-admin) CMD' | tail -n 1
tail -n 3 "$log"
printf 'PASS T10/E07 real agent-admin cron append within 120 seconds\n'

systemctl stop b41-agent
[[ -z $(ss -H -ltn 'sport = :15034') ]]
printf 'PASS T05 app stopped by service SIGINT and released port 15034\n'
