#!/usr/bin/env sh
set -eu
# shellcheck source=.bin/environment.sh
. "$(dirname "$0")/environment.sh"

if ! find_brew; then
	installer=$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)
	/bin/bash -c "${installer}"
	find_brew
fi
brew bundle install --file=.Brewfile --no-upgrade

if [ "${CI:-false}" != true ] && [ "$(uname -s)" = Darwin ] && [ ! -f "${HOME}/Library/LaunchAgents/com.github.domt4.homebrew-autoupdate.plist" ]; then
	brew autoupdate start 86400 --upgrade --cleanup --immediate --sudo
fi
