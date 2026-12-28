---
name: dotfiles-check
description: Validate Surgo/dotfiles or diagnose failures in its Homebrew, submodule, bat, Zsh, Vim, Neovim, Tree-sitter and Mason checks on Linux or macOS.
---

# Check Surgo/dotfiles

Run from the intended Surgo/dotfiles checkout root. Verify the repository
with `git rev-parse --show-toplevel` and inspect `git status --short`.
Use the same HOME, XDG data directories and Homebrew PATH as setup.

Run `.bin/check.sh` first. Keep its exit status and identify the first
failing section. Later sections may not have run.

- **Scripts**. Check executable bits and shell syntax. Report whether
  ShellCheck and shfmt were available.
- **Dependencies**. Inspect `git submodule status --recursive` for missing
  or mismatched gitlinks. Review the verbose Brewfile output. Use
  `$dotfiles-setup` if installation is requested.
- **bat**. For incompatible caches, use `.bin/build_bat.sh` with
  `XDG_CONFIG_HOME` set to the checkout's `.config` when repair is requested.
- **Zsh**. Inspect completion directory ownership and permissions. Keep
  `compaudit` enabled and avoid starting a nested tmux session.
- **Vim and Neovim**. Follow the assertions in `.bin/check_vim.vim` and
  `.bin/check_nvim.lua`. Use configured dependency names rather than fixed
  counts. Preserve callback errors and inspect the Mason log on failure.

When authorized to repair missing parsers or Mason tools, run
`.bin/check.sh --install`. This also rebuilds the bat cache. Wait for it to
finish and rerun `.bin/check.sh` without repair flags. Report the platform,
failed or skipped checks and any remaining Git changes.
