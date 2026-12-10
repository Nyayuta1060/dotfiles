#!/usr/bin/env bash
set -euo pipefail

if (($#)); then
  if (($# == 1)) && [[ "$1" == -h || "$1" == --help ]]; then
    printf '%s\n' '使い方: ./setup.sh'
    exit 0
  fi
  printf '%s\n' '使い方: ./setup.sh' >&2
  exit 2
fi

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

printf '%s\n' 'dotfiles のセットアップ' \
  '  1) Ubuntu 26.04 Desktop の一括セットアップ' \
  '  2) 設定ファイルのリンクのみ' \
  '  3) LaTeX の追加（Ubuntu 26.04）' \
  '  4) Ubuntu 26.04 Desktop の一括セットアップと LaTeX の追加' \
  '  q) 終了'

while true; do
  printf '番号を選択してください [q] '
  if ! read -r choice; then
    printf '\n'
    exit 0
  fi

  case "$choice" in
    1) scripts=(bootstrap.sh) ;;
    2) scripts=(install.sh) ;;
    3) scripts=(setup-latex.sh) ;;
    4) scripts=(bootstrap.sh setup-latex.sh) ;;
    q|Q|"") exit 0 ;;
    *) printf '%s\n' '1〜4 または q を入力してください。'; continue ;;
  esac
  break
done

printf '\n%s\n' '実行予定'
for script in "${scripts[@]}"; do
  "$repo_dir/$script" --dry-run
done

printf '\nこの内容で実行しますか？ [y/N] '
if ! read -r answer; then
  printf '\n'
  exit 0
fi
case "$answer" in
  y|Y|yes|YES) ;;
  *) exit 0 ;;
esac

for script in "${scripts[@]}"; do
  "$repo_dir/$script"
done
