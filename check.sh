#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$repo_dir"

for file in check.sh bootstrap.sh install.sh home/bashrc home/shell/common.sh; do
  bash -n "$file"
done
sh -n home/profile

if command -v zsh >/dev/null 2>&1; then
  zsh -n home/zshrc
  zsh -n home/shell/common.sh
else
  printf '%s\n' 'skip  Zsh validation (zsh not installed)'
fi

./install.sh --dry-run >/dev/null

if command -v ghostty >/dev/null 2>&1; then
  ghostty_check_dir="$(mktemp -d)"
  trap 'rmdir -- "$ghostty_check_dir"' EXIT
  XDG_CONFIG_HOME="$ghostty_check_dir" \
    ghostty +validate-config --config-file="$repo_dir/config/ghostty/config"
else
  printf '%s\n' 'skip  Ghostty validation (ghostty not installed)'
fi

printf '%s\n' 'Dotfiles checks passed.'
