#!/usr/bin/env sh
# Sourced by scripts in .bin. Resolve paths relative to the checkout.
set -eu
root=$(CDPATH='' cd "$(dirname "$0")/.." && pwd)
cd "${root}"
export XDG_CONFIG_HOME="${root}/.config"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-${HOME}/.cache}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-${HOME}/.local/state}"
export ZDOTDIR="${XDG_CONFIG_HOME}/zsh"
export ZSH_TMUX_AUTOSTARTED=true

find_brew() {
	if command -v brew >/dev/null; then
		return 0
	fi
	for prefix in /opt/homebrew /home/linuxbrew/.linuxbrew /usr/local; do
		if [ -x "${prefix}/bin/brew" ]; then
			export PATH="${prefix}/bin:${PATH}"
			return 0
		fi
	done
	return 1
}
