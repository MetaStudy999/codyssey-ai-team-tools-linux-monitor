#!/bin/bash
# Bridge the mission's key-file setting to the unmodified supplied app.
set -euo pipefail
export PATH=/usr/sbin:/usr/bin:/sbin:/bin

if [[ $EUID == 0 || $(id -un) != agent-admin ]]; then
  printf 'Run the supplied app as non-root agent-admin.\n' >&2
  exit 2
fi

AGENT_HOME=${AGENT_HOME:-/srv/agent-app}
AGENT_PORT=${AGENT_PORT:-15034}
AGENT_UPLOAD_DIR=${AGENT_UPLOAD_DIR:-"$AGENT_HOME/upload_files"}
AGENT_LOG_DIR=${AGENT_LOG_DIR:-/var/log/agent-app}
AGENT_KEY_PATH=${AGENT_KEY_PATH:-"$AGENT_HOME/api_keys/t_secret.key"}
key_dir="$AGENT_HOME/api_keys"
alias_path="$key_dir/secret.key"

if [[ "$AGENT_HOME" != /* || "$AGENT_KEY_PATH" != "$key_dir/t_secret.key" ||
      ! -f "$AGENT_KEY_PATH" || ! -r "$AGENT_KEY_PATH" || -L "$AGENT_KEY_PATH" ]]; then
  printf 'AGENT_KEY_PATH must name the readable t_secret.key file under AGENT_HOME/api_keys.\n' >&2
  exit 2
fi
if [[ ! -L "$alias_path" || $(readlink -- "$alias_path") != t_secret.key ]]; then
  printf 'The supplied app needs api_keys/secret.key as a relative link to t_secret.key.\n' >&2
  exit 2
fi

case "$(uname -m)" in
  x86_64) app="$AGENT_HOME/agent-app-linux-x86" ;;
  aarch64|arm64) app="$AGENT_HOME/agent-app-linux-arm64" ;;
  *) printf 'Unsupported application architecture.\n' >&2; exit 2 ;;
esac

export AGENT_HOME AGENT_PORT AGENT_UPLOAD_DIR AGENT_LOG_DIR
AGENT_KEY_PATH="$key_dir" exec "$app"
