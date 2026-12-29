---
name: dotfiles-setup
description: Set up or refresh Surgo/dotfiles on Linux or macOS, resume an interrupted installation, or reproduce the setup CI job. Use dotfiles-check for validation alone.
---

# Set up Surgo/dotfiles

1. Use the existing Surgo/dotfiles checkout. In Codex Cloud each task is
   isolated. Do not propose or create a worktree unless requested.
   Confirm the repository root with `git rev-parse --show-toplevel`, change
   to it and inspect `git status --short` and `git submodule status`.
   If invoked from another project, locate the intended checkout first.
2. Check the prerequisites in `.github/README.md`. Verify Git, `curl`, `make`,
   a C compiler, unzip, Node.js, npm and Python 3 with pip and venv.
   Put an existing nonstandard Homebrew installation on PATH first.
3. Choose the command that matches the request.
   - For workstation setup or a retry, run `.bin/init.sh`. On macOS this
     installs apps and configures system preferences and the login shell.
     Use this mode only when those changes are intended.
   - For an explicit update, run `.bin/update.sh`. This regenerates
     `~/.config/git/ignore` and installs macOS system updates on a Mac.
   - For CI reproduction, use a disposable environment with a dedicated
     home. Run the following commands in order and stop on failure.

```sh
export CI=true NONINTERACTIVE=1 TERM=xterm-256color
.bin/init.sh
.bin/init.sh
.bin/check.sh
```

Allow Tree-sitter and Mason to finish. If a step fails, identify the first
failure before retrying. Use `$dotfiles-check` for diagnosis. Compare Git
status before and after setup and report unexpected changes.

## Configure the local Codex CLI

For the default model, merge the top-level `model` entry from
`.config/codex/config.toml.template` into `~/.codex/config.toml`.
Preserve existing settings. Codex Cloud selects its model separately.
