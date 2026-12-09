# Shared shell setup for bash and zsh.

path_prepend() {
  [ -d "$1" ] || return 0
  case ":$PATH:" in
    *":$1:"*) ;;
    *) PATH="$1:$PATH" ;;
  esac
}

path_append() {
  [ -d "$1" ] || return 0
  case ":$PATH:" in
    *":$1:"*) ;;
    *) PATH="$PATH:$1" ;;
  esac
}

up() {
  local levels="${1-1}"
  local destination="$PWD"
  local climbed=0

  case "$levels" in
    *[!0-9]*) levels="" ;;
  esac
  # Strip leading zeroes so the requested count can be compared as a string.
  levels="${levels#"${levels%%[!0]*}"}"
  if [ "$#" -gt 1 ] || [ -z "$levels" ]; then
    printf '%s\n' 'Usage: up [positive number of levels]' >&2
    return 2
  fi

  while [ "$climbed" != "$levels" ] && [ "$destination" != / ]; do
    destination="${destination%/*}"
    destination="${destination:-/}"
    climbed=$((climbed + 1))
  done

  cd -- "$destination"
}

path_prepend "$HOME/bin"
path_prepend "$HOME/.local/bin"
path_prepend "$HOME/.progate/bin"
path_append "$HOME/.lmstudio/bin"

export GOOGLE_CLOUD_PROJECT="nyayutas-project"
export STM32_PRG_PATH="$HOME/STMicroelectronics/STM32Cube/STM32CubeProgrammer/bin"
export STM32CubeMX_PATH="$HOME/STM32CubeMX"

export PYENV_ROOT="$HOME/.pyenv"
path_prepend "$PYENV_ROOT/bin"

[ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"
[ -f "$HOME/.atuin/bin/env" ] && . "$HOME/.atuin/bin/env"

if [ -x /home/linuxbrew/.linuxbrew/bin/brew ]; then
  eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
fi


# Interactive aliases shared by bash and zsh.
case $- in
  *i*)
    alias cursor='/opt/cursor/cursor.AppImage --no-sandbox'

    command -v eza >/dev/null 2>&1 && alias ls='eza --icons'
    command -v eza >/dev/null 2>&1 && alias ll='eza -lah --icons'
    command -v eza >/dev/null 2>&1 && alias la='eza -a --icons'
    command -v eza >/dev/null 2>&1 && alias tree='eza --tree'

    command -v batcat >/dev/null 2>&1 && alias cat='batcat'
    command -v batcat >/dev/null 2>&1 && alias bat='batcat'

    command -v rg >/dev/null 2>&1 && alias grep='rg'
    command -v fdfind >/dev/null 2>&1 && alias fd='fdfind'
    command -v btm >/dev/null 2>&1 && alias top='btm'
    command -v nvim >/dev/null 2>&1 && alias vim='nvim'
    ;;
esac

# Machine-local settings take precedence over shared defaults.
[ -f "$HOME/.shell_local" ] && . "$HOME/.shell_local"
