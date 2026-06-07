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

[ -f "$HOME/.shell_local" ] && . "$HOME/.shell_local"
