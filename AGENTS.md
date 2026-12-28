# Surgo/dotfiles

Apply these guidelines only to work on this repository. The checkout may
be the user's home directory. Preserve local files, secrets and unrelated
changes. Stage only the intended paths.

## Dependencies

- Insert submodules alphabetically by path in `.gitmodules`. Keep each
  section together and avoid reordering unrelated entries.
- Sort `.Brewfile` entries alphabetically within each platform and package
  type. Keep shared packages available on both Linux and macOS.
- Manage Vim and Neovim plugins as Git submodules. Keep unrelated gitlinks
  pinned. Review upstream changes before changing a pin.
- Pin GitHub Actions to full commit SHAs.

## Implementation and verification

- Follow `.editorconfig`. Use POSIX sh for `.bin/*.sh` and keep setup
  repeatable. Keep executable setup and check logic in `.bin/`.
- Use `$dotfiles-setup` for installation and `$dotfiles-check` for validation.
  Run `.bin/check.sh` after changing configuration or scripts.
- For setup changes, follow `.github/workflows/test.yml` in an isolated
  environment. Report which platforms actually ran.
