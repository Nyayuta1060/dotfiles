#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
backup_suffix=".dotfiles-backup-$(date +%Y%m%d%H%M%S)"
dry_run=false
check_links=false
link_errors=false
force=false
backup=true
only_group=""
group_found=false

usage() {
  cat <<'EOF'
Usage: ./install.sh [options]

Options:
  -n, --dry-run    Show planned changes without creating links
      --check-links  Verify that installed links point to this checkout
      --only GROUP Install one group: shell, git, mise, starship, ghostty,
                   zed, micro, nvim, atuin, fcitx5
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
    --check-links)
      check_links=true
      ;;
    --only)
      if (($# < 2)) || [[ -z "$2" || "$2" == -* ]]; then
        echo "Missing group for --only" >&2
        usage >&2
        exit 1
      fi
      only_group="$2"
      shift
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
  local group="$1"
  local source="$2"
  local target="$3"

  if [[ -n "$only_group" && "$group" != "$only_group" ]]; then
    return 0
  fi
  group_found=true

  if $check_links; then
    if [[ -e "$source" && -L "$target" && -e "$target" &&
          "$(readlink -f -- "$target")" == "$(readlink -f -- "$source")" ]]; then
      log "ok    $target -> $source"
    else
      log "error $target (expected a link to $source)" >&2
      link_errors=true
    fi
    return 0
  fi

  if [[ ! -e "$source" ]]; then
    log "error missing source: $source" >&2
    return 1
  fi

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

link_file shell "$repo_dir/home/zshrc" "$HOME/.zshrc"
link_file shell "$repo_dir/home/bashrc" "$HOME/.bashrc"
link_file shell "$repo_dir/home/profile" "$HOME/.profile"
link_file git "$repo_dir/home/gitconfig" "$HOME/.gitconfig"
link_file git "$repo_dir/config/git/dotfiles.gitconfig" "$HOME/.gitconfig.dotfiles"
link_file git "$repo_dir/home/gitignore_global" "$HOME/.gitignore_global"
link_file shell "$repo_dir/home/shell/common.sh" "$config_home/shell/common.sh"
link_file shell "$repo_dir/home/shell/fzf.zsh" "$config_home/shell/fzf.zsh"

link_file mise "$repo_dir/config/mise/conf.d/dotfiles-cli.toml" "$config_home/mise/conf.d/dotfiles-cli.toml"
link_file starship "$repo_dir/config/starship.toml" "$config_home/starship.toml"
link_file ghostty "$repo_dir/config/ghostty/config" "$config_home/ghostty/config"
link_file zed "$repo_dir/config/zed/settings.json" "$config_home/zed/settings.json"
link_file micro "$repo_dir/config/micro/settings.json" "$config_home/micro/settings.json"
link_file nvim "$repo_dir/config/nvim" "$config_home/nvim"
link_file atuin "$repo_dir/config/atuin/config.toml" "$config_home/atuin/config.toml"
link_file fcitx5 "$repo_dir/config/fcitx5/config" "$config_home/fcitx5/config"
link_file fcitx5 "$repo_dir/config/fcitx5/profile" "$config_home/fcitx5/profile"

if ! $group_found; then
  log "error unknown install group: $only_group" >&2
  usage >&2
  exit 1
fi

if $link_errors; then
  exit 1
fi
