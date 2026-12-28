#!/usr/bin/env sh
set -eu
echo "## Rebuild zsh completions"
ZSH_TMUX_AUTOSTARTED=true zsh -ic 'autoload -Uz compaudit && compaudit && compinit -i -d "$ZSH_COMPDUMP"'
