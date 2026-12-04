#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
config_home="${XDG_CONFIG_HOME:-$HOME/.config}"
mise_manifest="$repo_dir/config/mise/conf.d/dotfiles-cli.toml"
apt_packages=(
  bat build-essential ca-certificates curl direnv eza fcitx5 fcitx5-mozc
  fonts-jetbrains-mono fonts-noto-cjk fzf gh ghostty git less libvulkan1
  micro ripgrep starship atuin unzip wl-clipboard xclip xz-utils zoxide zsh
  zsh-autosuggestions zsh-syntax-highlighting
)

usage() {
  printf '%s\n' 'Usage: ./bootstrap.sh [--dry-run]' \
    'Install packages and dotfiles on Ubuntu 26.04 Desktop.'
}

if (($# > 1)); then
  usage >&2
  exit 1
fi

case "${1-}" in
  "")
    ;;
  --dry-run)
    printf '%s\n' 'sudo apt-get update'
    printf 'sudo apt-get install -y %s\n' "${apt_packages[*]}"
    printf '%s\n' 'Install mise and Zed if missing.' "Install tools from $mise_manifest"
    "$repo_dir/install.sh" --dry-run
    exit
    ;;
  -h|--help)
    usage
    exit
    ;;
  *)
    usage >&2
    exit 1
    ;;
esac

if ((EUID == 0)); then
  printf '%s\n' 'Run bootstrap.sh as your regular user. It uses sudo for apt only.' >&2
  exit 1
fi

. /etc/os-release
if [[ "${ID:-}:${VERSION_ID:-}" != ubuntu:26.04 ]]; then
  printf '%s\n' 'Package setup requires Ubuntu 26.04. Run ./install.sh for links only.' >&2
  exit 1
fi

"$repo_dir/install.sh" --dry-run >/dev/null

sudo apt-get update
sudo apt-get install -y "${apt_packages[@]}"

bootstrap_tmp="$(mktemp -d)"
trap 'rm -rf -- "$bootstrap_tmp"' EXIT
export PATH="$HOME/.local/bin:$PATH"

if ! command -v mise >/dev/null 2>&1; then
  curl --proto '=https' --proto-redir '=https' -fsSL https://mise.run -o "$bootstrap_tmp/mise.sh"
  mkdir -p "$HOME/.local/bin"
  MISE_INSTALL_PATH="$HOME/.local/bin/mise" sh "$bootstrap_tmp/mise.sh"
fi

(
  cd "$bootstrap_tmp"
  MISE_GLOBAL_CONFIG_FILE="$mise_manifest" mise install
)

if ! zed --version 2>/dev/null | grep -qi '^zed '; then
  curl --proto '=https' --proto-redir '=https' -fsSL https://zed.dev/install.sh -o "$bootstrap_tmp/zed.sh"
  TMPDIR="$bootstrap_tmp" ZED_CHANNEL=stable sh "$bootstrap_tmp/zed.sh"
fi

ghostty_dir="$config_home/ghostty"
ghostty_local="$ghostty_dir/config.local"
if [[ ! -e "$ghostty_local" && ! -L "$ghostty_local" ]]; then
  shell_overrides=""
  if [[ -e "$ghostty_dir/config" || -e "$ghostty_dir/config.ghostty" ]]; then
    # Ghostty otherwise reports the shell from SHELL even when no command is configured.
    shell_overrides="$(SHELL= ghostty +show-config |
      sed -n '/^command = [[:space:]]*$/d; /^command = /p; /^shell-integration = /p')"
  fi

  if [[ -z "$shell_overrides" ]]; then
    shell_overrides=$'command = direct:/usr/bin/zsh\nshell-integration = zsh'
  fi

  mkdir -p "$ghostty_dir"
  (
    set -o noclobber
    printf '%s\n' "$shell_overrides" > "$ghostty_local"
  )
fi

"$repo_dir/install.sh"

printf '%s\n' 'Bootstrap complete. Open a new terminal to load the shell configuration.'
