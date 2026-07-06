# dotfiles

個人環境の設定ファイルを管理するリポジトリです。

## 構成

- `home/`: `$HOME` 直下に置く設定
- `home/shell/common.sh`: bash/zsh から読む共通 shell 設定
- `home/gitignore_global`: Git のグローバル ignore 設定
- `config/`: `$XDG_CONFIG_HOME`、通常は `~/.config` 配下に置く設定
- `install.sh`: 管理対象ファイルをホームディレクトリへシンボリックリンクするスクリプト
- Neovim: `config/nvim/` を編集すると `~/.config/nvim` に反映されます
- `prompts/`: AI assistant 用の汎用プロンプト、作業方針、質問票

## 使い方

```sh
./install.sh
```

既存ファイルがある場合は、上書きせずに `.dotfiles-backup-YYYYmmddHHMMSS` を付けて退避します。

```sh
./install.sh --dry-run
./install.sh --force
./install.sh --force --no-backup
```

## ローカル設定

マシン固有の設定は dotfiles に直接書かず、以下のローカルファイルに分離します。

- `~/.shell_local`: shell 用の PATH、環境変数、alias など
- `~/.gitconfig.local`: Git のローカル設定
- `~/.gitignore_global`: OS、エディタ、一時ファイルなどの共通 ignore

## 依存ツールの目安

すべて必須ではありません。インストール済みのものだけ読み込みます。

- shell: `bash`, `zsh`
- shell tools: `atuin`, `mise`, `zoxide`, `direnv`
- CLI replacements: `eza`, `batcat`, `rg`, `fdfind`, `btm`, `nvim`
- runtimes: `pyenv`, `pyenv-virtualenv`, `nvm`, `cargo`
- development: `gh`, `ros-jazzy`, `colcon-argcomplete`

## 復元

退避されたファイルを戻す場合は、対象のシンボリックリンクを削除してからバックアップを元の名前に戻します。

```sh
rm ~/.bashrc
mv ~/.bashrc.dotfiles-backup-YYYYmmddHHMMSS ~/.bashrc
```
