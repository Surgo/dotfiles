#!/usr/bin/env sh

set -eu

echo "## Update global .gitignore file"
mkdir -p "${HOME}/.config/git"
target="${HOME}/.config/git/ignore"
tmp=$(mktemp "${target}.XXXXXX")
trap 'rm -f "${tmp}"' EXIT
gibo update
gibo dump \
	Agents \
	Ansible \
	Archives \
	Backup \
	Diff \
	GPG \
	Linux \
	macOS \
	Mercurial \
	Terraform \
	Vagrant \
	Vim \
	VisualStudioCode \
	Windows \
	Xcode >"${tmp}"
if ! cmp -s "${tmp}" "${target}"; then
	cat "${tmp}" >"${target}"
fi
