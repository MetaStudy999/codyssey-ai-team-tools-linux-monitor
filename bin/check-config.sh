#!/bin/bash
# 읽기 전용 환경 계약 확인. 설치·계정·서비스·방화벽·파일을 변경하지 않는다.
set -u

check_config() {
  local home="${AGENT_HOME:-/srv/agent-app}"
  local port="${AGENT_PORT:-15034}"
  local upload="${AGENT_UPLOAD_DIR:-$home/upload_files}"
  local key="${AGENT_KEY_PATH:-$home/api_keys/t_secret.key}"
  local logs="${AGENT_LOG_DIR:-/var/log/agent-app}"
  local failed=0

  if [[ "$home" != /* || "$home" == / || "$home" == */ || "$home" == *$'\n'* || "$home" == *$'\r'* ]]; then
    printf '[ERROR] AGENT_HOME: absolute app directory without trailing slash required.\n' >&2
    failed=1
  fi
  if [[ "$port" != 15034 ]]; then
    printf '[ERROR] AGENT_PORT must be 15034 for B4-1.\n' >&2
    failed=1
  fi
  if [[ "$upload" != "$home/upload_files" ]]; then
    printf '[ERROR] AGENT_UPLOAD_DIR must equal AGENT_HOME/upload_files.\n' >&2
    failed=1
  fi
  if [[ "$key" != "$home/api_keys/t_secret.key" ]]; then
    printf '[ERROR] AGENT_KEY_PATH must equal AGENT_HOME/api_keys/t_secret.key.\n' >&2
    failed=1
  fi
  if [[ "$logs" != /var/log/agent-app ]]; then
    printf '[ERROR] AGENT_LOG_DIR must be /var/log/agent-app for B4-1.\n' >&2
    failed=1
  fi
  if [[ "${CPU_LIMIT:-20}" != 20 || "${MEM_LIMIT:-10}" != 10 || "${DISK_LIMIT:-80}" != 80 ]]; then
    printf '[ERROR] Official CPU/MEM/DISK thresholds are fixed at 20/10/80.\n' >&2
    failed=1
  fi
  (( failed == 0 )) || return 2
  printf '[OK] B4-1 environment values match the mission contract (configuration only).\n'
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
  if (( $# != 0 )); then
    printf 'Usage: bash bin/check-config.sh\n' >&2
    exit 2
  fi
  check_config
fi
