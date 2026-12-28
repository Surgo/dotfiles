#!/usr/bin/env sh

set -eu

echo "## Configure 1Password SSH agent"

# https://www.1password.dev/ssh/agent
AGENT_DIR="${HOME}/Library/Group Containers/2BUA8C4S2C.com.1password/t"

if [ -d "${AGENT_DIR}" ]; then
  mkdir -p "${HOME}/.1password"
  ln -sfn "${AGENT_DIR}/agent.sock" "${HOME}/.1password/agent.sock"
fi
