# Environment Notes

このファイルは、AI assistant が作業前提を把握するための環境メモです。
変わりやすい情報は、必要に応じてコマンドで再確認してください。

## Machine

- Home: `/home/nyayuta`
- Main dotfiles repo: `/home/nyayuta/workspace/dotfiles`
- OS: Ubuntu 24.04.4 LTS noble
- Kernel at last check: Linux 6.8.0-94-generic x86_64
- Timezone used in this environment: Asia/Tokyo
- Primary shell in this session: bash

## Managed Configs

- Dotfiles は `/home/nyayuta/workspace/dotfiles` を編集する。
- Neovim config は `/home/nyayuta/workspace/dotfiles/config/nvim` を編集する。
- `~/.config/nvim` は dotfiles 側への symlink として扱う。
- AI 用プロンプトは `/home/nyayuta/workspace/dotfiles/prompts` で管理する。

## Tool Versions at Last Check

- Git: 2.43.0
- Neovim: 0.9.5

## Useful Checks

```sh
git status --short
uname -a
lsb_release -a
git --version
nvim --version
```

## Privacy and Security Posture

- この dotfiles は個人利用のプライベートな作業環境を前提にする。
- セキュリティ上の一般論を過度に警告しすぎず、実用性を優先する。
- ただし、token、password、private key、復旧困難な破壊的操作は別扱いとし、平文保存や外部送信は避ける。
