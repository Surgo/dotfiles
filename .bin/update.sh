#!/usr/bin/env sh
set -eu
# shellcheck source=.bin/environment.sh
. "$(dirname "$0")/environment.sh"

case ${1:-} in
"" | --init) ;;
*)
	echo "Usage: $0 [--init]" >&2
	exit 2
	;;
esac

(
	set --
	if [ -n "${DOTFILES_GIT_REFERENCE:-}" ]; then
		set -- --reference "${DOTFILES_GIT_REFERENCE}" --dissociate
	fi
	git -c url.https://github.com/.insteadOf=git@github.com: submodule update --init --recursive "$@"
)
.bin/install_brew.sh
find_brew
if [ "${CI:-false}" != true ] && [ "$(uname -s)" = Darwin ]; then
	if [ "${1:-}" = --init ]; then
		.bin/configure_mac.sh
		.bin/configure_iterm2.sh
		.bin/configure_1password.sh
		.bin/change_default_shell_to_zsh.sh
	else
		.bin/update_mac.sh
	fi
fi
if [ "${1:-}" != --init ]; then
	.bin/update_gitignore_global.sh
fi
.bin/build_zcomp.sh
.bin/configure_nvim.sh
.bin/check.sh --install
