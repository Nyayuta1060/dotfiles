# dotfiles

個人環境の設定ファイルを管理するリポジトリです。

## 構成

- `home/`: `$HOME` 直下に置く設定
- `config/`: `$XDG_CONFIG_HOME`、通常は `~/.config` 配下に置く設定
- `install.sh`: 管理対象ファイルをホームディレクトリへシンボリックリンクするスクリプト

## 使い方

```sh
./install.sh
```

既存ファイルがある場合は、上書きせずに `.dotfiles-backup-YYYYmmddHHMMSS` を付けて退避します。
