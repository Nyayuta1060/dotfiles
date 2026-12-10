#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
config_home="${XDG_CONFIG_HOME:-$HOME/.config}"

usage() {
  printf '%s\n' 'Usage: ./check.sh [--installed]' \
    'Use --installed to diagnose this machine without applying changes.'
}

check_installed_ghostty() {
  local effective command shell
  local status=0

  if [[ ! -f "$config_home/ghostty/config" && ! -f "$config_home/ghostty/config.ghostty" ]]; then
    printf 'error Ghostty config missing in %s\n' "$config_home/ghostty" >&2
    return 1
  fi
  if ! ghostty +validate-config || ! effective="$(ghostty +show-config)"; then
    printf '%s\n' 'error Ghostty could not load its configuration' >&2
    return 1
  fi

  sed -n -E 's/^((command|initial-command|shell-integration) = .*)$/Ghostty \1/p' <<< "$effective"
  command="$(sed -n 's/^command = //p' <<< "$effective")"
  command="${command#direct:}"
  command="${command#shell:}"
  case "$command" in
    ""|*[[:space:]]*) return 0 ;;
    /*)
      if [[ ! -f "$command" || ! -x "$command" ]]; then
        printf 'error Ghostty launch command is not executable: %s\n' "$command" >&2
        status=1
      fi
      ;;
  esac

  shell="${command##*/}"
  case "$shell" in
    bash|dash|fish|ksh|nu|sh|zsh)
      if [[ ${TERM_PROGRAM:-} == ghostty && -z ${SSH_CONNECTION:-} && -z ${TMUX:-} &&
            -n "$1" && "$shell" != "$1" ]]; then
        printf 'warn  Ghostty is configured for %s, but the calling shell is %s\n' "$shell" "$1"
      fi
      ;;
  esac
  return "$status"
}

check_installed_atuin() (
  local config_dir="$config_home/atuin"
  local probe

  if [[ -f "$HOME/.atuin/config.toml" ]]; then
    config_dir="$HOME/.atuin"
  fi
  if [[ ${ATUIN_HOME:-} == /* ]]; then
    config_dir="$ATUIN_HOME"
  fi
  config_dir="${ATUIN_CONFIG_DIR:-$config_dir}"
  if [[ ! -f "$config_dir/config.toml" ]]; then
    printf 'error Atuin config missing: %s/config.toml\n' "$config_dir" >&2
    return 1
  fi

  probe="$(mktemp -d)" || return 1
  trap 'rm -rf -- "$probe"' EXIT
  cp -- "$config_dir/config.toml" "$probe/config.toml" || return 1

  # Ask Atuin to parse a copy without evaluating its hooks or opening its history.
  if ATUIN_HOME="$probe" ATUIN_CONFIG_DIR="$probe" XDG_CONFIG_HOME="$probe/xdg" \
    XDG_DATA_HOME="$probe/data" XDG_CACHE_HOME="$probe/cache" XDG_RUNTIME_DIR="$probe" \
    ATUIN_DOTFILES__ENABLED=false ATUIN_LOGS__ENABLED=false \
    atuin init zsh > "$probe/init.zsh" && [[ -s "$probe/init.zsh" ]]; then
    printf 'ok    Atuin loaded %s/config.toml\n' "$config_dir"
  else
    printf 'error Atuin could not load %s/config.toml\n' "$config_dir" >&2
    return 1
  fi
)

check_installed() {
  local current_shell tool executable
  local status=0

  "$repo_dir/install.sh" --check-links || status=1

  current_shell="$(ps -p "$PPID" -o comm= 2>/dev/null || true)"
  case "$current_shell" in
    bash|dash|fish|ksh|nu|sh|zsh) ;;
    *) current_shell="" ;;
  esac
  printf 'Calling shell: %s\n' "${current_shell:-unknown}"

  for tool in zsh ghostty atuin starship lazygit; do
    if executable="$(command -v "$tool")"; then
      printf 'ok    %s (%s)\n' "$tool" "$executable"
      case "$tool" in
        ghostty) check_installed_ghostty "$current_shell" || status=1 ;;
        atuin) check_installed_atuin || status=1 ;;
      esac
    else
      printf 'error %s is missing from PATH\n' "$tool" >&2
      status=1
    fi
  done

  return "$status"
}

if (($# > 1)); then
  usage >&2
  exit 2
fi
case "${1-}" in
  --installed)
    check_installed
    exit
    ;;
  -h|--help)
    usage
    exit
    ;;
  "")
    ;;
  *)
    usage >&2
    exit 2
    ;;
esac

cd "$repo_dir"

for file in check.sh bootstrap.sh install.sh setup.sh setup-latex.sh home/bashrc home/shell/common.sh; do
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
