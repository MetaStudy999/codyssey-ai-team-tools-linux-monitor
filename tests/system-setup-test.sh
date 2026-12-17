#!/usr/bin/env bash
# 읽기 전용 함수 및 가짜 명령 시험. 실제 SSH/UFW/계정 및 /etc는 변경하지 않는다.
set -Eeuo pipefail
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
# shellcheck source=../bin/mission-4-1-setup-system.sh
source "$here/../bin/mission-4-1-setup-system.sh"
passed=0
expect() {
    local name="$1"; shift
    if "$@"; then printf '[PASS] %s\n' "$name"; passed=$((passed+1))
    else printf '[FAIL] %s\n' "$name" >&2; exit 1
    fi
}
reject() {
    local name="$1"; shift
    if "$@"; then printf '[FAIL] %s\n' "$name" >&2; exit 1
    else printf '[PASS] %s\n' "$name"; passed=$((passed+1))
    fi
}

expect ubuntu22 supported_os ubuntu 22.04
expect ubuntu24 supported_os ubuntu 24.04
reject unsupported_os supported_os debian 13
expect local_console console_tty /dev/tty3
expect serial_console console_tty /dev/ttyS0
reject ssh_pty console_tty /dev/pts/1
ssh_ok() { ssh_effective_target <<< $'port 20022\npermitrootlogin no'; }
ssh_wrong_port() { ssh_effective_target <<< $'port 22\npermitrootlogin no'; }
ssh_extra_port() { ssh_effective_target <<< $'port 22\nport 20022\npermitrootlogin no'; }
ssh_root_allowed() { ssh_effective_target <<< $'port 20022\npermitrootlogin yes'; }
expect ssh_effective ssh_ok
reject ssh_old_port ssh_wrong_port
reject ssh_multiple_ports ssh_extra_port
reject ssh_root_login ssh_root_allowed

# 파일 내용 검사: 임시 파일만 사용.
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
printf 'Port 20022\nPermitRootLogin no\n' > "$scratch/safe.conf"
printf 'Port 22\n' > "$scratch/old.conf"
printf 'Match User root\nPermitRootLogin yes\n' > "$scratch/match.conf"
printf 'Include /tmp/other.conf\n' > "$scratch/include.conf"
expect target_config_directives ssh_directives_safe "$scratch/safe.conf" "$scratch/main.conf"
reject existing_port_conflict ssh_directives_safe "$scratch/old.conf" "$scratch/main.conf"
reject conditional_match_conflict ssh_directives_safe "$scratch/match.conf" "$scratch/main.conf"
reject nonstandard_include ssh_directives_safe "$scratch/include.conf" "$scratch/main.conf"

rules=$'Added user rules (see \'ufw status\' for running firewall):\nufw allow 20022/tcp\nufw allow 15034/tcp'
status=$'Status: active\nDefault: deny (incoming), allow (outgoing), disabled (routed)\n20022/tcp ALLOW IN Anywhere\n15034/tcp ALLOW IN Anywhere\n20022/tcp (v6) ALLOW IN Anywhere (v6)\n15034/tcp (v6) ALLOW IN Anywhere (v6)'
empty_rules() { rules_targets_only <<< 'None'; }
extra_rule() { rules_targets_only <<< "$rules"$'\nufw allow 22/tcp'; }
expect ufw_empty_rules empty_rules
actual_empty_rules() { rules_targets_only <<< $'Added user rules (see \'ufw status\' for running firewall):\n(None)'; }
contradictory_rules() { rules_targets_only <<< "$rules"$'\n(None)'; }
expect ufw_actual_empty_rules actual_empty_rules
reject ufw_contradictory_empty_marker contradictory_rules
expect ufw_exact_rules rules_complete "$rules"
reject ufw_extra_rule extra_rule
expect ufw_target_ipv6 ufw_active_target "$status" "$rules" yes
reject ufw_inactive ufw_active_target "${status/Status: active/Status: inactive}" "$rules" yes
reject ufw_wrong_default ufw_active_target "${status/deny (incoming)/allow (incoming)}" "$rules" yes
reject ufw_missing_ipv6 ufw_active_target "${status%$'\n'*}" "$rules" yes
expect ufw_ipv4_only ufw_active_target $'Status: active\nDefault: deny (incoming), allow (outgoing), disabled (routed)\n20022/tcp ALLOW IN Anywhere\n15034/tcp ALLOW IN Anywhere' "$rules" no

# 서비스/소켓 재시작 순서만 기록. 실제 systemctl 실행 금지.
calls=()
systemctl() { calls+=("$*"); return 0; }
socket_order() {
    calls=()
    restart_ssh socket yes &&
    [[ "${calls[*]}" == 'stop ssh.service daemon-reload restart ssh.socket start ssh.service' ]]
}
service_order() {
    calls=()
    restart_ssh service no && [[ "${calls[*]}" == 'restart ssh.service' ]]
}
expect socket_command_order socket_order
expect service_command_order service_order
# 복구 작업의 명령/인자는 가짜 함수로만 관측한다.
simulate_ssh_rollback() (
    rm() { printf 'remove-managed-config\n'; }
    sshd() { printf 'validate-original\n'; }
    restart_ssh() { printf 'restore-%s-%s\n' "$1" "$2"; }
    rollback_backup=/mock/backup
    rollback_mode=socket
    rollback_had_service=yes
    trap ssh_rollback EXIT
    exit 2
)
simulate_firewall_rollback() (
    ufw() { printf 'restore-inactive-ufw\n'; }
    cp() { printf 'restore-backup %s\n' "$*"; }
    rollback_backup=/mock/backup
    trap firewall_rollback EXIT
    exit 2
)
ssh_rollback_test() {
    local result rc
    result=$(simulate_ssh_rollback 2>/dev/null) && return 1 || rc=$?
    [[ "$rc" == 2 && "$result" == $'remove-managed-config\nvalidate-original\nrestore-socket-yes' ]]
}
firewall_rollback_test() {
    local result rc
    result=$(simulate_firewall_rollback 2>/dev/null) && return 1 || rc=$?
    [[ "$rc" == 2 && "$result" == $'restore-inactive-ufw\nrestore-backup -a /mock/backup/ufw/. /etc/ufw/\nrestore-backup -a /mock/backup/ufw-default /etc/default/ufw' ]]
}
expect ssh_rollback_commands ssh_rollback_test
expect firewall_rollback_commands firewall_rollback_test

# NSS/ID 가짜 응답. 시스템 계정 데이터에 접근하지 않는다.
scenario=correct
getent() {
    case "$1:${2:-}" in
      passwd:agent-admin) printf 'agent-admin:x:1001:1001::/home/agent-admin:/bin/bash\n' ;;
      passwd:agent-dev) printf 'agent-dev:x:1002:1002::/home/agent-dev:/bin/bash\n' ;;
      passwd:agent-test) printf 'agent-test:x:1003:1003::/home/agent-test:/bin/bash\n' ;;
      passwd:) if [[ "$scenario" == outsider_primary ]]; then printf 'outsider:x:1004:1102::/home/outsider:/bin/bash\n'; else printf 'root:x:0:0::/root:/bin/bash\n'; fi ;;
      group:agent-common) printf 'agent-common:x:1101:agent-admin,agent-dev,agent-test\n' ;;
      group:agent-core) if [[ "$scenario" == extra_core ]]; then printf 'agent-core:x:1102:agent-admin,agent-dev,outsider\n'; else printf 'agent-core:x:1102:agent-admin,agent-dev\n'; fi ;;
      *) return 2 ;;
    esac
}
id() {
    case "$1:$2" in
      -gn:*) printf '%s\n' "$2" ;;
      -nG:agent-admin) printf 'agent-admin agent-common agent-core\n' ;;
      -nG:agent-dev) printf 'agent-dev agent-core agent-common\n' ;;
      -nG:agent-test) if [[ "$scenario" == test_core ]]; then printf 'agent-test agent-common agent-core\n'; else printf 'agent-test agent-common\n'; fi ;;
      *) return 2 ;;
    esac
}
expect roles_correct users_target
scenario=test_core
reject test_in_core users_target
scenario=extra_core
reject outsider_in_core users_target
scenario=outsider_primary
reject outsider_primary_core users_target
reject all_apply_is_blocked bash "$here/../bin/mission-4-1-setup-system.sh" all --apply
reject invalid_stage bash "$here/../bin/mission-4-1-setup-system.sh" invalid --check
printf '[PASS] %s mock/read-only checks; no real settings changed.\n' "$passed"
