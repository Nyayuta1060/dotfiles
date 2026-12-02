if (( ! $+commands[fzf] )); then
  return
fi

() {
  local fd_command fzf_integration
  if (( $+commands[fd] )); then
    fd_command=fd
  elif (( $+commands[fdfind] )); then
    fd_command=fdfind
  fi

  if [[ -n "$fd_command" ]]; then
    export FZF_CTRL_T_COMMAND="${FZF_CTRL_T_COMMAND-$fd_command --hidden --exclude .git}"
    export FZF_ALT_C_COMMAND="${FZF_ALT_C_COMMAND-$fd_command --type d --hidden --exclude .git}"
  fi

  local directory_preview='eza --tree --level=2 --icons --color=always -- {} 2>/dev/null || ls -la -- {}'
  local file_preview='bat --style=numbers --color=always --paging=never -- {} 2>/dev/null || batcat --style=numbers --color=always --paging=never -- {} 2>/dev/null || file -- {}'

  if [[ ! -v FZF_CTRL_T_OPTS ]]; then
    export FZF_CTRL_T_OPTS="--preview 'if [ -d {} ]; then $directory_preview; elif [ -f {} ]; then $file_preview; fi'"
  fi
  if [[ ! -v FZF_ALT_C_OPTS ]]; then
    export FZF_ALT_C_OPTS="--preview '$directory_preview'"
  fi

  if fzf_integration=$(fzf --zsh 2>/dev/null); then
    eval "$fzf_integration"
  fi
}
