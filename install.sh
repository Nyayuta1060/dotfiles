#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
backup_suffix=".dotfiles-backup-$(date +%Y%m%d%H%M%S)"

link_file() {
  local source="$1"
  local target="$2"

  mkdir -p "$(dirname "$target")"

  if [[ -L "$target" && "$(readlink "$target")" == "$source" ]]; then
    return
  fi

  if [[ -e "$target" || -L "$target" ]]; then
    mv "$target" "${target}${backup_suffix}"
  fi

  ln -s "$source" "$target"
}

link_file "$repo_dir/home/zshrc" "$HOME/.zshrc"
link_file "$repo_dir/home/bashrc" "$HOME/.bashrc"
link_file "$repo_dir/home/profile" "$HOME/.profile"
link_file "$repo_dir/home/gitconfig" "$HOME/.gitconfig"

link_file "$repo_dir/config/ghostty/config" "${XDG_CONFIG_HOME:-$HOME/.config}/ghostty/config"
link_file "$repo_dir/config/zed/settings.json" "${XDG_CONFIG_HOME:-$HOME/.config}/zed/settings.json"
link_file "$repo_dir/config/micro/settings.json" "${XDG_CONFIG_HOME:-$HOME/.config}/micro/settings.json"
link_file "$repo_dir/config/atuin/config.toml" "${XDG_CONFIG_HOME:-$HOME/.config}/atuin/config.toml"
link_file "$repo_dir/config/fcitx5/config" "${XDG_CONFIG_HOME:-$HOME/.config}/fcitx5/config"
link_file "$repo_dir/config/fcitx5/profile" "${XDG_CONFIG_HOME:-$HOME/.config}/fcitx5/profile"
