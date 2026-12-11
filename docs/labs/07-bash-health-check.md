# B4-1 제7장 실습. Bash 관제 스크립트와 정상 동작 확인

> 격리 Bash 분기 시험 4/4 PASS. 실제 사용자 VM 및 평가 재현 NOT_VERIFIED.

[교안](../chapters/07-bash-health-check.md) · [평가 안내](../evaluation/EVALUATION_GUIDE.md)

## 실습 7.1 — 격리 폴더와 코드

일반 계정 Bash에서 새 임시 폴더를 사용한다. 기존 스크립트는 덮어쓰지 않는다.

```bash
work=$(mktemp -d) && cd "$work"
```

```bash
cat > monitor.sh <<'SH'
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
```

local은 함수 내부 변수, read -r은 역슬래시를 그대로 읽는다. < <(...)는 명령 출력을 입력으로 전달한다. LC_ALL=C는 상태 문자열을 일정하게 유지한다. sudo -n은 암호 입력 없이 허용된 읽기 전용 조회만 수행한다. 권한이 없다면 경고를 남긴다. BASH_SOURCE 조건은 테스트에서 source할 때 자동 실행을 막는다.

## 실습 7.2 — 모의 분기 시험

```bash
cat > test_monitor.sh <<'SH'
#!/usr/bin/env bash
set -eu
source ./monitor.sh
check() {
  local name=$1 expected=$2 needle=$3 output rc=0
  output=$(main) || rc=$?
  [[ "$rc" == "$expected" && "$output" == *"$needle"* ]] || {
    printf 'FAIL %s rc=%s %s\n' "$name" "$rc" "$output"; exit 1;
  }
  printf 'PASS %s\n' "$name"
}
find_pid() { echo 123; }
port_open() { return 0; }
firewall_active() { return 0; }
check normal 0 '[OK] TCP 15034 listening'
firewall_active() { return 1; }
check warning 0 '[WARNING]'
port_open() { return 1; }
check port_missing 1 '[ERROR] TCP 15034'
find_pid() { return 1; }
check process_missing 1 '[ERROR] target process'
SH
bash -n monitor.sh
bash -n test_monitor.sh
bash test_monitor.sh
sha256sum monitor.sh test_monitor.sh
```

함수를 가상 결과로 교체해 분기와 종료 코드를 시험한다. 실제 앱이나 방화벽을 시작/중지하지 않는다. 실제 격리 컨테이너 Bash 5.2.37에서 4건 PASS. SHA-256: monitor.sh 51c69545420acf5f8cee118c0e4ca7a0a5d35864feb59432680985fe16bd3af5; test_monitor.sh c45d53fa5cf1e0ab5130f2d057d53ed825f544ea7cce66556c23c802938de60a. 이 결과는 조회 명령 자체의 실제 VM 동작을 보증하지 않는다.

## 실습 7.3 — 전용 VM에 설치 (조건부)

제2~6장, 계정/권한, 백업·콘솔·승인을 확인한다. 기존 경로가 있으면 중단하고 임의로 덮어쓰지 않는다. 제5장 /srv/agent-app 설계 기준이다.

```bash
(
  set -e
  sudo -n true
  test -f monitor.sh
  if sudo -n test -e /srv/agent-app/bin || sudo -n test -L /srv/agent-app/bin; then
    echo 'STOP: existing bin; inspect separately'; exit 1
  fi
  sudo -n install -d -o agent-dev -g agent-core -m 2750 /srv/agent-app/bin
  sudo -n install -o agent-dev -g agent-core -m 750 monitor.sh /srv/agent-app/bin/monitor.sh
  sudo -n stat -c '%a %U %G %n' /srv/agent-app/bin/monitor.sh
  sudo -n -u agent-admin test -x /srv/agent-app/bin/monitor.sh
)
```

## 실습 7.4 — 실제 앱과 재현

제6장 앱을 일반 계정으로 실행한 전용 VM에서 실제 APP_PATH와 FIREWALL을 맞춘다. 아래는 x86/UFW 예시다.

```bash
sudo -n -u agent-admin env APP_PATH=/srv/agent-app/agent-app-linux-x86 FIREWALL=ufw /srv/agent-app/bin/monitor.sh
rc=$?
printf 'exit=%s\n' "$rc"
sudo -n ss -ltnp 'sport = :15034'
```

앱 종료는 제6장의 Ctrl+C로만 수행하고 다시 관제하여 exit 1을 확인한다. 포트 없음 분기는 모의 시험으로 별도 확인한다. 정상 운영 방화벽을 끄지 않는다. stat·id·실제 출력·종료값·시간을 기록한다. 제8장 자원 측정 및 제9장 로그는 아직 미구현.

## 사용자 수행 기록

- [ ] 환경·승인·복구 조건 확인
- [ ] 실제 실행/출력·환경·날짜·커밋·증거 경로 기록
- [ ] 평가 질의에 직접 설명 및 재현

사용자 직접 수행 및 실제 앱 상태: NOT_VERIFIED.
