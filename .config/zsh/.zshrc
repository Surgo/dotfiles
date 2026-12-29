# Powerlevel10k instant prompt; keep this at the top
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Skip an empty system completion directory on container images.
if [[ -d /usr/local/share/zsh/site-functions ]]; then
  local -a site_functions=(/usr/local/share/zsh/site-functions/*(ND))
  if (( ! ${#site_functions} )); then
    fpath=(${fpath:#/usr/local/share/zsh/site-functions})
  fi
  unset site_functions
fi

# Paths for Oh My Zsh
ZSH="${ZDOTDIR:-$HOME}/ohmyzsh"
ZSH_CUSTOM="${ZDOTDIR:-$ZSH}/custom"

# Theme
ZSH_THEME="powerlevel10k/powerlevel10k"

# Configure plugins
## Oh My Zsh
DISABLE_AUTO_UPDATE=true
DISABLE_MAGIC_FUNCTIONS=true
ZSH_TMUX_AUTOSTART=true
ZSH_TMUX_FIXTERM=true
ZSH_TMUX_CONFIG="${XDG_CONFIG_HOME:-$HOME}/tmux/tmux.conf"
ZSH_TMUX_UNICODE=true

HISTFILE="${XDG_STATE_HOME}/zsh/history"
[[ -d "${HISTFILE:h}" ]] || mkdir -p "${HISTFILE:h}"
HISTORY_BASE="${XDG_CACHE_HOME}/directory_history"

## zsh-autosuggestions
ZSH_AUTOSUGGEST_MANUAL_REBIND=true
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=black,bg=blue,bold,underline"

## python
PYTHON_AUTO_VRUN=true
PYTHON_VENV_NAME=".venv"


# Plugins
plugins=()
## OS specific
case "${OSTYPE}" in
  darwin*)
    plugins+=(brew keychain macos)
  ;;
  linux*)
    plugins+=(systemd)
  ;;
esac
## Utilities
plugins+=(1password aliases command-not-found direnv dotenv per-directory-history sudo)
## Colorize
plugins+=(colored-man-pages colorize)
## Devtools
plugins+=(codex tmux vscode)
plugins+=(docker docker-compose)
plugins+=(git gitfast gitignore gh tig)
plugins+=(aws terraform)
plugins+=(pip python uv)
# plugins+=(bundler gem rails rake ruby)
plugins+=(fnm node npm yarn)
plugins+=(rust)
# plugins+=(golang)
## External
plugins+=(zsh-autosuggestions zsh-syntax-highlighting)
### https://github.com/zsh-users/zsh-completions/issues/603
fpath=("${ZSH_CUSTOM}/plugins/zsh-completions/src" $fpath)
source "${ZSH}/oh-my-zsh.sh"

setopt no_share_history
setopt inc_append_history

# Remove when ohmyzsh/ohmyzsh#13929 and ohmyzsh/ohmyzsh#14180 are merged
zmodload zsh/datetime
_per_directory_history_fix() {
  HISTFILE="${_per_directory_history_directory}"
  [[ -o hist_ignore_space && "$1" == " "* ]] && return 0
  print -r -- ": ${EPOCHSECONDS}:0;${1%%$'\n'}" >>| "${_per_directory_history_global}"
  return 0
}
add-zsh-hook zshaddhistory _per_directory_history_fix

if [ -x "$(command -v fnm)" ]; then
  # fnm env writes its initial version notice even at the error log level.
  local fnm_log_level="${FNM_LOGLEVEL:-info}"
  local fnm_init
  if fnm_init=$(fnm env --use-on-cd --shell zsh --log-level quiet); then
    eval "${fnm_init}"
    export FNM_LOGLEVEL="${fnm_log_level}"
  else
    print -u2 -- "fnm initialization failed. Run fnm env --use-on-cd --shell zsh to diagnose."
  fi
  unset fnm_init fnm_log_level
fi

# To customize prompt, run `p10k configure` or edit ~/.config/zsh/.p10k.zsh.
[[ ! -f "${ZDOTDIR:-$HOME}/.p10k.zsh" ]] || source "${ZDOTDIR:-$HOME}/.p10k.zsh"
