#!/usr/bin/env sh
set -eu
# shellcheck source=.bin/environment.sh
. "$(dirname "$0")/environment.sh"
find_brew
case ${1:-} in
"") export DOTFILES_INSTALL=0 ;;
--install) export DOTFILES_INSTALL=1 ;;
*)
	echo "Usage: $0 [--install]" >&2
	exit 2
	;;
esac

echo "## Check scripts"
for script in .bin/*.sh; do
	test -x "${script}"
	sh -n "${script}"
done
for file in .zshenv .config/zsh/.zshenv .config/zsh/.zshrc; do
	zsh -n "${file}"
done
if command -v shellcheck >/dev/null; then
	shellcheck --rcfile=.config/shellcheckrc .bin/*.sh
fi
if command -v shfmt >/dev/null; then
	shfmt -d .bin/*.sh
fi

echo "## Check dependencies"
HOMEBREW_NO_AUTO_UPDATE=1 brew bundle check --file=.Brewfile --no-upgrade --verbose
modules=$(git submodule status --recursive)
if printf '%s\n' "${modules}" | grep '^[^ ]'; then
	echo "Submodules do not match the checkout" >&2
	exit 1
fi
echo "## Check bat"
if [ "${DOTFILES_INSTALL}" = 1 ]; then
	.bin/build_bat.sh
fi
if ! bat --list-themes --color=never | grep -Fx "Catppuccin Mocha"; then
	echo "Cannot load Catppuccin Mocha. Run .bin/build_bat.sh then retry .bin/check.sh." >&2
	exit 1
fi

echo "## Check Zsh"
zsh -ic '
	compaudit &&
	[[ -n ${_comps[git]} ]] &&
	whence -w omz p10k _zsh_autosuggest_start _zsh_highlight
'

echo "## Check Vim"
vim -N -u .config/vim/vimrc -i NONE -n -es .config/vim/vimrc \
	-S .bin/check_vim.vim

echo "## Check Neovim"
check_nvim() {
	nvim --headless --cmd 'let g:dotfiles_check = 1' .config/nvim/init.lua \
		-c 'lua vim.schedule(function()
		local ok, err = pcall(dofile, ".bin/check_nvim.lua")
		if not ok then
			print(err)
			vim.cmd("noautocmd cquit")
		end
		vim.cmd("noautocmd qa!")
	end)'
}
check_nvim || {
	status=$?
	if [ "${status}" -ne 75 ] || [ "${DOTFILES_INSTALL}" != 1 ]; then
		exit "${status}"
	fi
	echo "Mason reported ENOTCONN after installation. Verifying without repairs." >&2
	DOTFILES_INSTALL=0 check_nvim
}
