#!/usr/bin/env bash
# 미션 4-1: 3개 단계(SSH, UFW 방화벽, 사용자/그룹)의 격리 VM 설정 도구.
# 기본은 읽기 전용 점검. 실제 변경은 전용 VM 콘솔에서 --apply와 확인 입력 필요.
set -Eeuo pipefail
export LC_ALL=C
export PATH=/usr/sbin:/usr/bin:/sbin:/bin
readonly SSH_CONF=/etc/ssh/sshd_config
readonly SSH_DROP=/etc/ssh/sshd_config.d/00-b41-lab.conf
readonly -a USERS=(agent-admin agent-dev agent-test)
readonly -a GROUP_NAMES=(agent-common agent-core)

message() { printf '%s\n' "$*"; }
die() { message "[STOP] $*" >&2; exit 2; }
usage() {
    cat <<'HELP'
사용법: sudo bash bin/mission-4-1-setup-system.sh <ssh|firewall|users|all> [--check|--apply]
  --check (기본): 구성 조회만 수행. all은 세 영역을 조회.
  --apply: 선택한 한 영역만 변경. 신규 전용 VM 콘솔과 스냅샷 확보 필수.
  실행 순서: ssh -> 별도 PC에서 일반 계정 SSH 접속 확인 -> firewall -> users
  종료 코드: 0 통과, 1 미충족, 2 조건/충돌 중단, 그 외 비정상 종료는 오류.
HELP
}
supported_os() {
    [[ "$1" == ubuntu && ( "$2" == 22.04 || "$2" == 24.04 ) ]]
}
console_tty() {
    [[ "$1" =~ ^/dev/(tty[0-9]+|ttyS[0-9]+|ttyAMA[0-9]+|hvc[0-9]+|console)$ ]]
}
environment_check() {
    (( EUID == 0 )) || die '관리 권한이 필요합니다. sudo bash로 실행하세요.'
    # shellcheck source=/etc/os-release
    . /etc/os-release
    supported_os "${ID:-}" "${VERSION_ID:-}" || die 'Ubuntu 22.04/24.04 LTS 전용입니다.'
    [[ "$(ps -p 1 -o comm=)" == systemd ]] || die 'systemd가 실행되는 VM이 필요합니다.'
}
require_commands() {
    local tool
    local -a required=(systemctl systemd-detect-virt flock)
    case "$1" in
        ssh|firewall|all) required+=(sshd ss ufw) ;;
    esac
    case "$1" in
        users|all) required+=(getent id groupadd useradd) ;;
    esac
    for tool in "${required[@]}"; do
        command -v "$tool" >/dev/null || die "필요한 패키지/명령이 없습니다: $tool (초기 패키지 준비부터 확인)"
    done
}
apply_guard() {
    local terminal reply
    [[ -z "${SSH_CONNECTION:-}${SSH_CLIENT:-}${SSH_TTY:-}" ]] || die 'SSH 연결 중에는 변경하지 않습니다.'
    [[ -t 0 ]] || die '직접 VM 콘솔에 로그인하세요.'
    # sudo의 자체 의사 터미널(pty) 대신 원래 콘솔을 확인한다.
    terminal=${SUDO_TTY:-$(tty)}
    console_tty "$terminal" || die '가상 콘솔(tty/serial/hvc)에서만 변경할 수 있습니다. SSH/일반 pts 터미널은 금지합니다.'
    systemd-detect-virt --vm --quiet || die '가상 머신을 확인하지 못했습니다. 운영 환경에서는 적용하지 않습니다.'
    message '전용 실습 VM, 복구 콘솔 로그인, 스냅샷 및 관리자 계정이 준비된 경우만 실행하세요.'
    read -r -p "확인했다면 APPLY $1 입력: " reply || die '확인 입력 없음'
    [[ "$reply" == "APPLY $1" ]] || die '취소했습니다.'
}
new_backup() {
    local target
    umask 077
    target=$(mktemp -d "/root/b41-$1.XXXXXXXX") || die '백업 경로 생성 실패'
    printf '%s\n' "$target"
}

# SSH: sshd -T는 설정의 실제 해석값을 출력한다. Match/사용자 지정 리슨 주소는 별도 검토.
ssh_effective_target() {
    awk '$1=="port" {ports++; if($2!=20022) bad=1}
         $1=="permitrootlogin" {roots++; if($2!="no") bad=1}
         END {exit !(ports==1 && roots==1 && !bad)}'
}
ssh_directives_safe() {
    awk -v main="$2" '
      tolower($1)=="match" || tolower($1)=="listenaddress" {bad=1}
      tolower($1) ~ /^(match|listenaddress|include|port|permitrootlogin)=/ {bad=1}
      tolower($1)=="include" && FILENAME!=main {bad=1}
      tolower($1)=="port" && ($2!="20022" || NF!=2) {bad=1}
      tolower($1)=="permitrootlogin" && (tolower($2)!="no" || NF!=2) {bad=1}
      END {exit bad?1:0}' "$1"
}
ssh_layout_safe() {
    local f
    [[ -f "$SSH_CONF" && ! -L "$SSH_CONF" && -d /etc/ssh/sshd_config.d && ! -L /etc/ssh/sshd_config.d ]] || return 1
    # 표준 Include 하나만 허용. 다른 Include, Match 및 명시적 충돌 설정은 수정하지 않는다.
    awk 'tolower($1)=="include" {
           n++; if(NF!=2 || $2!="/etc/ssh/sshd_config.d/*.conf") bad=1
         } END {exit !(n==1 && !bad)}' "$SSH_CONF" || return 1
    for f in "$SSH_CONF" /etc/ssh/sshd_config.d/*.conf; do
        [[ -e "$f" || -L "$f" ]] || continue
        [[ -f "$f" && ! -L "$f" ]] || return 1
        ssh_directives_safe "$f" "$SSH_CONF" || return 1
    done
}
ssh_config_target() {
    local output
    output=$(sshd -T) || return 1
    ssh_effective_target <<< "$output"
}
ssh_listener_target() {
    local target old
    target=$(ss -H -ltnp 'sport = :20022') || return 1
    old=$(ss -H -ltnp 'sport = :22') || return 1
    [[ -n "$target" && -z "$old" ]] || return 1
    # ssh.service는 sshd, ssh.socket은 systemd가 포트를 소유할 수 있다.
    if systemctl is-active --quiet ssh.socket; then
        grep -Eq '"(sshd|systemd)"' <<< "$target"
    else
        systemctl is-active --quiet ssh.service && grep -q '"sshd"' <<< "$target"
    fi
}
ssh_check() {
    sshd -t || { message '[CHECK] SSH 설정 문법 확인 실패'; return 1; }
    sshd -T | grep -E '^(port|permitrootlogin) ' || return 1
    ss -H -ltnp 'sport = :20022' || return 1
    if ssh_layout_safe && ssh_config_target && ssh_listener_target; then
        message '[PASS] SSH 20022 리슨 및 Root 원격 로그인 금지 설정 확인'
    else
        message '[CHECK] SSH 요구값 미충족 또는 사용자 정의 설정 검토 필요'; return 1
    fi
}
# UFW: 설정된 사용자 규칙만 검사한다. 임의의 기존 규칙을 삭제하지 않는다.
rules_targets_only() {
    awk '
      /^[[:space:]]*$/ {next}
      /^Added user rules \(see .ufw status. for running firewall\):$/ {next}
      /^(None|\(None\))$/ {empty++; next}
      /^ufw allow 20022\/tcp$/ {a++; next}
      /^ufw allow 15034\/tcp$/ {b++; next}
      {bad=1}
      END {exit !(a<=1 && b<=1 && empty<=1 && !(empty && (a || b)) && !bad)}'
}
rules_complete() {
    rules_targets_only <<< "$1" &&
    grep -Fxq 'ufw allow 20022/tcp' <<< "$1" &&
    grep -Fxq 'ufw allow 15034/tcp' <<< "$1"
}
ufw_active_target() {
    local status="$1" rules="$2" ipv6="$3"
    rules_complete "$rules" || return 1
    grep -Fxq 'Status: active' <<< "$status" || return 1
    grep -Eq '^Default: deny \(incoming\), allow \(outgoing\),' <<< "$status" || return 1
    grep -Eq '^20022/tcp[[:space:]]+ALLOW IN[[:space:]]+Anywhere[[:space:]]*$' <<< "$status" || return 1
    grep -Eq '^15034/tcp[[:space:]]+ALLOW IN[[:space:]]+Anywhere[[:space:]]*$' <<< "$status" || return 1
    if [[ "$ipv6" == yes ]]; then
        grep -Eq '^20022/tcp \(v6\)[[:space:]]+ALLOW IN[[:space:]]+Anywhere \(v6\)[[:space:]]*$' <<< "$status" &&
        grep -Eq '^15034/tcp \(v6\)[[:space:]]+ALLOW IN[[:space:]]+Anywhere \(v6\)[[:space:]]*$' <<< "$status"
    fi
}
ipv6_setting() {
    if grep -Eq '^IPV6=yes$' /etc/default/ufw; then printf yes
    elif grep -Eq '^IPV6=no$' /etc/default/ufw; then printf no
    else return 1
    fi
}
firewall_check() {
    local status rules ipv6
    status=$(ufw status verbose) || return 1
    rules=$(ufw show added) || return 1
    ipv6=$(ipv6_setting) || return 1
    printf '%s\n%s\n' "$status" "$rules"
    if ufw_active_target "$status" "$rules" "$ipv6"; then
        message '[PASS] UFW 기본 수신 차단 및 20022/15034 TCP 사용자 허용 규칙 확인'
    else
        message '[CHECK] UFW 요구값 미충족 또는 기존 사용자 규칙 검토 필요'; return 1
    fi
}
other_firewall_guard() {
    if systemctl is-active --quiet firewalld.service || systemctl is-active --quiet nftables.service; then
        die '다른 방화벽 서비스가 활성 상태입니다. 중복 적용하지 않습니다.'
    fi
}

# 기존 SSH 접속 방식을 유지한다. 24.04 소켓 방식은 daemon-reload 후 socket 재시작.
ssh_mode() {
    local p unit fragment drops
    local -a drop_paths=()
    for unit in ssh.service ssh.socket; do
        fragment=$(systemctl show -p FragmentPath --value "$unit") || return 1
        [[ -z "$fragment" || "$fragment" == /lib/systemd/system/* || "$fragment" == /usr/lib/systemd/system/* ]] || return 1
        drops=$(systemctl show -p DropInPaths --value "$unit") || return 1
        read -r -a drop_paths <<< "$drops"
        for p in "${drop_paths[@]}"; do
            case "$p" in
                /run/systemd/generator*/ssh.socket.d/*|/usr/lib/systemd/system/*|/lib/systemd/system/*) ;;
                *) return 1 ;;
            esac
        done
    done
    if systemctl is-active --quiet ssh.socket; then
        [[ "${VERSION_ID:-}" == 24.04 ]] || return 1
        printf 'socket\n'
    elif systemctl is-active --quiet ssh.service; then
        # 비활성인데 다음 부팅 시 socket이 시작될 설정이면 자동 변경하지 않는다.
        if systemctl is-enabled --quiet ssh.socket; then return 1; fi
        printf 'service\n'
    else
        return 1
    fi
}
restart_ssh() {
    local mode="$1" had_service="$2"
    if [[ "$mode" == socket ]]; then
        systemctl stop ssh.service || return 1
        systemctl daemon-reload || return 1
        systemctl restart ssh.socket || return 1
        if [[ "$had_service" == yes ]]; then systemctl start ssh.service || return 1; fi
    else
        systemctl restart ssh.service || return 1
    fi
}
# 실패/중단 시 이번 실행에서 만든 SSH 설정만 제거하고 원래 방식으로 복구 시도.
ssh_rollback() {
    local rc=$?
    trap - EXIT HUP INT TERM
    if (( rc != 0 )); then
        message "[ROLLBACK] 원래 SSH 설정 복구 시도 (백업: $rollback_backup)" >&2
        if ! rm -f -- "$SSH_DROP" || ! sshd -t || ! restart_ssh "$rollback_mode" "$rollback_had_service"; then
            message '[STOP] 자동 복구 실패. VM 콘솔에서 백업 또는 스냅샷을 복구하세요.' >&2
        fi
    fi
    exit "$rc"
}
ssh_apply() {
    local mode had_service=no backup status listener
    # 소켓 활성화 환경에서 sshd -t가 요구하는 표준 임시 디렉터리.
    if [[ ! -e /run/sshd && ! -L /run/sshd ]]; then
        install -d -o root -g root -m 0755 /run/sshd
    fi
    [[ -d /run/sshd && ! -L /run/sshd && "$(stat -c '%u:%g:%a' /run/sshd)" == 0:0:755 ]] ||
        die 'SSH 임시 디렉터리 소유권/권한을 검토하세요.'
    sshd -t || die '기존 SSH 설정 자체의 문법 오류를 먼저 해결하세요.'
    if ssh_check; then message '[SKIP] 이미 올바른 상태입니다.'; return 0; fi
    ssh_layout_safe || die 'SSH에 명시적 충돌/Match/사용자 정의 Include 또는 심볼릭 링크가 있습니다. 수동 검토 필요.'
    [[ ! -e "$SSH_DROP" && ! -L "$SSH_DROP" ]] || die '기존 관리용 파일을 덮어쓰지 않습니다.'
    mode=$(ssh_mode) || die '지원하지 않는 SSH 서비스/소켓 상태 또는 사용자 정의 systemd 설정입니다.'
    if systemctl is-active --quiet ssh.service; then had_service=yes; fi
    # 20022가 다른 프로세스에 점유된 상태라면 시작하지 않는다.
    listener=$(ss -H -ltnp 'sport = :20022') || die '포트 조회 실패'
    [[ -z "$listener" ]] || die 'TCP 20022 포트가 이미 사용 중입니다.'
    other_firewall_guard
    status=$(ufw status verbose) || die 'UFW 현재 상태 조회 실패'
    if grep -Fxq 'Status: active' <<< "$status"; then
        firewall_check || die '활성 UFW가 대상 정책과 다릅니다. 새 SSH 포트 허용 및 기존 규칙을 수동 검토하세요.'
    elif ! grep -Fxq 'Status: inactive' <<< "$status"; then
        die 'UFW 상태 확인 불가'
    fi
    backup=$(new_backup ssh)
    cp -a /etc/ssh "$backup/"
    systemctl cat ssh.service > "$backup/ssh.service.txt"
    systemctl cat ssh.socket > "$backup/ssh.socket.txt" 2>/dev/null || true
    message "백업(비밀 포함, 공유 금지): $backup"
    # noclobber로 기존 파일을 덮어쓰지 않는다. 생성에 실패하면 복구 trap을 걸지 않는다.
    (set -o noclobber; umask 022; printf '# B4-1 managed lab configuration\nPort 20022\nPermitRootLogin no\n' > "$SSH_DROP") || die '설정 파일 신규 생성 실패'
    # EXIT trap은 함수의 지역 변수가 해제된 후 실행될 수 있으므로 복구 인자를 전역에 보존.
    rollback_backup="$backup"
    rollback_mode="$mode"
    rollback_had_service="$had_service"
    trap ssh_rollback EXIT
    trap 'exit 2' HUP INT TERM
    sshd -t || die 'SSH 설정 문법 검사 실패'
    ssh_config_target || die '유효 SSH 설정이 목표값과 다릅니다.'
    restart_ssh "$mode" "$had_service" || die 'SSH 재시작 실패'
    ssh_check || die '새 SSH 리슨/유효 설정 검증 실패'
    trap - EXIT HUP INT TERM
    message '별도 PC에서 일반 계정으로 SSH 20022 접속 및 Root 차단을 직접 확인하세요.'
}

# 방화벽은 초기 비활성 UFW, 또는 이미 목표 상태일 때만 자동화한다.
firewall_rollback() {
    local rc=$?
    trap - EXIT HUP INT TERM
    if (( rc != 0 )); then
        message "[ROLLBACK] 이번 UFW 변경 복구 시도 (백업: $rollback_backup)" >&2
        # 적용 전 비활성이었음이 확인된 전용 VM에만 도달한다.
        if ! ufw --force disable || ! cp -a "$rollback_backup/ufw/." /etc/ufw/ || ! cp -a "$rollback_backup/ufw-default" /etc/default/ufw; then
            message '[STOP] 자동 복구 실패. 콘솔 및 VM 스냅샷으로 복구하세요.' >&2
        fi
    fi
    exit "$rc"
}
firewall_apply() {
    local status rules backup reply
    other_firewall_guard
    if firewall_check; then message '[SKIP] 이미 올바른 상태입니다.'; return 0; fi
    ssh_check || die '먼저 SSH 설정을 완료하세요.'
    status=$(ufw status verbose) || die 'UFW 상태 조회 실패'
    grep -Fxq 'Status: inactive' <<< "$status" || die '이미 활성인 UFW 정책을 변경하지 않습니다. 수동 검토 필요.'
    rules=$(ufw show added) || die 'UFW 기존 규칙 조회 실패'
    rules_targets_only <<< "$rules" || die '기존에 다른 UFW 규칙이 있어 자동 변경을 중단합니다.'
    read -r -p '별도 PC 일반 계정 SSH 20022 접속을 확인했다면 SSH_OK 입력: ' reply || die '확인 입력 없음'
    [[ "$reply" == SSH_OK ]] || die '방화벽 활성화를 취소했습니다.'
    backup=$(new_backup ufw)
    cp -a /etc/ufw "$backup/"
    cp -a /etc/default/ufw "$backup/ufw-default"
    printf '%s\n%s\n' "$status" "$rules" > "$backup/status-before.txt"
    message "백업: $backup"
    rollback_backup="$backup"
    trap firewall_rollback EXIT
    trap 'exit 2' HUP INT TERM
    # 원격 접속 허용 규칙을 먼저 추가하고 나머지 수신은 기본 차단한다.
    ufw allow 20022/tcp
    ufw allow 15034/tcp
    ufw default deny incoming
    ufw default allow outgoing
    ufw --force enable
    firewall_check || die 'UFW 최종 상태 검증 실패'
    trap - EXIT HUP INT TERM
    message '외부에서 SSH 재접속과 허용/차단 포트의 실제 연결 결과를 확인하세요.'
}
# 역할 계정 확인: 역할 그룹, 개인 기본 그룹, 홈·셸, 예외 그룹을 검사.
sorted_words() { tr ' ,' '\n' | sed '/^$/d' | sort; }
role_groups() {
    case "$1" in
        agent-admin|agent-dev) printf 'agent-common,agent-core\n' ;;
        agent-test) printf 'agent-common\n' ;;
        *) return 1 ;;
    esac
}
users_target() {
    local user group wanted actual entry login rest uid gid gecos home shell primary_gid passwd_entries
    for user in "${USERS[@]}"; do
        entry=$(getent passwd "$user") || return 1
        IFS=: read -r login rest uid gid gecos home shell <<< "$entry"
        [[ "$login" == "$user" && "$uid" =~ ^[1-9][0-9]*$ && "$home" == "/home/$user" && "$shell" == /bin/bash ]] || return 1
        [[ "$(id -gn "$user")" == "$user" ]] || return 1
        wanted=$(printf '%s %s\n' "$user" "$(role_groups "$user")" | sorted_words)
        actual=$(id -nG "$user" | sorted_words) || return 1
        [[ "$actual" == "$wanted" ]] || return 1
    done
    passwd_entries=$(getent passwd) || return 1
    for group in "${GROUP_NAMES[@]}"; do
        entry=$(getent group "$group") || return 1
        IFS=: read -r login rest primary_gid actual <<< "$entry"
        case "$group" in
            agent-common) wanted=$(printf '%s\n' agent-admin agent-dev agent-test | sort) ;;
            agent-core) wanted=$(printf '%s\n' agent-admin agent-dev | sort) ;;
        esac
        [[ "$(sorted_words <<< "$actual")" == "$wanted" ]] || return 1
        # 역할 그룹이 다른 계정의 기본 그룹인 경우에도 중단한다.
        if awk -F: -v g="$primary_gid" '$4==g {found=1} END {exit !found}' <<< "$passwd_entries"; then return 1; fi
    done
}
users_check() {
    local name
    for name in "${USERS[@]}"; do id "$name" || true; done
    for name in "${GROUP_NAMES[@]}"; do getent group "$name" || true; done
    if users_target; then message '[PASS] 3개 계정 및 2개 역할 그룹의 구성원 확인'
    else message '[CHECK] 사용자/그룹 구성 미충족'; return 1
    fi
}
identities_absent() {
    local name
    for name in "${USERS[@]}"; do
        if getent passwd "$name" >/dev/null || getent group "$name" >/dev/null ||
           [[ -e "/home/$name" || -L "/home/$name" ]]; then return 1; fi
    done
    for name in "${GROUP_NAMES[@]}"; do
        if getent group "$name" >/dev/null; then return 1; fi
    done
}
users_apply() {
    local name backup
    if users_check; then message '[SKIP] 이미 요구된 구성이므로 변경하지 않습니다.'; return 0; fi
    identities_absent || die '기존/부분 생성 계정·그룹·홈 충돌. 사용자 삭제나 권한 변경 없이 중단합니다.'
    [[ -d /home && ! -L /home ]] || die '표준 /home 디렉터리가 아닙니다.'
    backup=$(new_backup users)
    cp -a /etc/passwd /etc/group /etc/shadow /etc/gshadow "$backup/"
    message "백업(비밀번호 해시 포함, 공유 금지): $backup"
    # 중간 실패 시 계정을 임의 삭제하지 않는다. VM 스냅샷으로 복구한다.
    for name in "${GROUP_NAMES[@]}"; do groupadd "$name" || die '그룹 생성 실패: 스냅샷 복구 필요'; done
    for name in "${USERS[@]}"; do
        useradd -m -U -d "/home/$name" -s /bin/bash -G "$(role_groups "$name")" "$name" ||
            die '사용자 생성 실패: 스냅샷 복구 필요'
    done
    users_check || die '최종 역할 확인 실패: 스냅샷 복구 필요'
    message '인증용 비밀번호/키 또는 sudo 권한은 설정하지 않았습니다.'
}
main() {
    local stage="${1:---help}" action="${2:---check}" failed=0
    if [[ "$stage" == --help || "$stage" == -h ]]; then usage; return 0; fi
    (( $# <= 2 )) || die '옵션이 너무 많습니다.'
    case "$stage" in ssh|firewall|users|all) ;; *) usage; die '알 수 없는 단계' ;; esac
    case "$action" in --check|--apply) ;; *) usage; die '알 수 없는 옵션' ;; esac
    [[ "$stage" != all || "$action" == --check ]] || die 'all은 조회 전용입니다. 변경은 단계별로 진행하세요.'
    environment_check
    require_commands "$stage"
    if [[ "$action" == --apply ]]; then
        apply_guard "$stage"
        # 동일 스크립트의 동시 실행 방지. /run의 잠금은 실제 변경 때만 생성.
        exec 9>/run/lock/b41-system-setup.lock
        flock -n 9 || die '다른 초기 설정 작업이 진행 중입니다.'
        "${stage}_apply"
    elif [[ "$stage" == all ]]; then
        for stage in ssh firewall users; do
            "${stage}_check" || failed=1
        done
        return "$failed"
    else
        "${stage}_check"
    fi
}
if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then main "$@"; fi
