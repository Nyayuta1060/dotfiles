# dotfiles

個人環境の設定ファイルを管理するリポジトリです。

## 構成

- `home/`: `$HOME` 直下に置く設定
- `home/shell/common.sh`: bash/zsh から読む共通 shell 設定
- `home/gitignore_global`: Git のグローバル ignore 設定
- `config/`: `$XDG_CONFIG_HOME`、通常は `~/.config` 配下に置く設定
- `install.sh`: 管理対象ファイルをホームディレクトリへシンボリックリンクするスクリプト
- `check.sh`: シェル設定、リンク元、Ghostty 設定を検証するスクリプト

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

`--only` を使うと、指定したグループだけをインストールできます。
対象の一覧は `./install.sh --help` で確認できます。

```sh
./install.sh --only ghostty --dry-run
./install.sh --only ghostty
```

## ローカル設定

マシン固有の設定は dotfiles に直接書かず、以下のローカルファイルに分離します。

- `~/.shell_local` は PATH や環境変数を調整するときに使います。[サンプル](home/shell_local.example)
- `~/.gitconfig.local` は Git の名前やメールアドレスを上書きするときに使います。[サンプル](home/gitconfig.local.example)

必要なサンプルをホームディレクトリの対応する名前にコピーして、使う行のコメントを外します。

Ghostty は設定ディレクトリの `config.local` を任意で読み込みます。
既存の設定で起動シェルを指定している場合は、リンクに切り替える前に
`command` と `shell-integration` の値を `config.local` に移してください。
Linuxbrew の zsh を使う場合は、[サンプル](config/ghostty/config.local.example) の
2 行を使えます。

## 依存ツールの目安

すべて必須ではありません。インストール済みのものだけ読み込みます。

- shell: `bash`, `zsh`
- shell tools: `atuin`, `mise`, `zoxide`, `direnv`
- CLI replacements: `eza`, `batcat`, `rg`, `fdfind`, `btm`, `nvim`
- runtimes: `pyenv`, `pyenv-virtualenv`, `nvm`, `cargo`
- development: `gh`, `ros-jazzy`, `colcon-argcomplete`

## 設定の検証

```sh
./check.sh
```

Zsh と Ghostty の検証は、対応するコマンドが見つかった場合に実行します。

## 復元

退避されたファイルを戻す場合は、対象のシンボリックリンクを削除してからバックアップを元の名前に戻します。

```sh
rm ~/.bashrc
mv ~/.bashrc.dotfiles-backup-YYYYmmddHHMMSS ~/.bashrc
```
