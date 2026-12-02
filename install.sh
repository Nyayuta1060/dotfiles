#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
backup_suffix=".dotfiles-backup-$(date +%Y%m%d%H%M%S)"
dry_run=false
force=false
backup=true

usage() {
  cat <<'EOF'
Usage: ./install.sh [options]

Options:
  -n, --dry-run    Show planned changes without creating links
  -f, --force      Allow replacing existing files when --no-backup is used
      --no-backup  Do not create .dotfiles-backup-* files before replacing
  -h, --help       Show this help
EOF
}

while (($#)); do
  case "$1" in
    -n|--dry-run)
      dry_run=true
      ;;
    -f|--force)
      force=true
      ;;
    --no-backup)
      backup=false
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
  shift
done

log() {
  printf '%s\n' "$*"
}

link_file() {
  local source="$1"
  local target="$2"

  if [[ -L "$target" && "$(readlink "$target")" == "$source" ]]; then
    log "skip  $target"
    return
  fi

  if [[ -e "$target" || -L "$target" ]]; then
    if ! $backup && ! $force; then
      log "error $target exists; use --force with --no-backup to replace it" >&2
      return 1
    fi
  fi

  if $dry_run; then
    log "link  $target -> $source"
    return
  fi

  mkdir -p "$(dirname "$target")"

  if [[ -e "$target" || -L "$target" ]]; then
    if $backup; then
      mv "$target" "${target}${backup_suffix}"
      log "backup ${target}${backup_suffix}"
    else
      rm -f "$target"
      log "remove $target"
    fi
  fi

  ln -s "$source" "$target"
  log "link  $target -> $source"
}

config_home="${XDG_CONFIG_HOME:-$HOME/.config}"

link_file "$repo_dir/home/zshrc" "$HOME/.zshrc"
link_file "$repo_dir/home/bashrc" "$HOME/.bashrc"
link_file "$repo_dir/home/profile" "$HOME/.profile"
link_file "$repo_dir/home/gitconfig" "$HOME/.gitconfig"
link_file "$repo_dir/config/git/dotfiles.gitconfig" "$HOME/.gitconfig.dotfiles"
link_file "$repo_dir/home/gitignore_global" "$HOME/.gitignore_global"
link_file "$repo_dir/home/shell/common.sh" "$config_home/shell/common.sh"
link_file "$repo_dir/home/shell/fzf.zsh" "$config_home/shell/fzf.zsh"

link_file "$repo_dir/config/mise/conf.d/dotfiles-cli.toml" "$config_home/mise/conf.d/dotfiles-cli.toml"
link_file "$repo_dir/config/ghostty/config" "$config_home/ghostty/config"
link_file "$repo_dir/config/zed/settings.json" "$config_home/zed/settings.json"
link_file "$repo_dir/config/micro/settings.json" "$config_home/micro/settings.json"
link_file "$repo_dir/config/nvim" "$config_home/nvim"
link_file "$repo_dir/config/atuin/config.toml" "$config_home/atuin/config.toml"
link_file "$repo_dir/config/fcitx5/config" "$config_home/fcitx5/config"
link_file "$repo_dir/config/fcitx5/profile" "$config_home/fcitx5/profile"
