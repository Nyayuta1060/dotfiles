# dotfiles

個人環境の設定ファイルを管理するリポジトリです。

## 構成

- `home/`: `$HOME` 直下に置く設定
- `home/shell/common.sh`: bash/zsh から読む共通 shell 設定
- `home/gitignore_global`: Git のグローバル ignore 設定
- `config/`: `$XDG_CONFIG_HOME`、通常は `~/.config` 配下に置く設定
- `install.sh`: 管理対象ファイルをホームディレクトリへシンボリックリンクするスクリプト
- `bootstrap.sh` は Ubuntu 26.04 のパッケージ導入と設定のリンクをまとめて実行します
- `setup.sh` はセットアップ方法を対話式で選べます
- `setup-latex.sh` と `templates/latex-ja/` は LaTeX が必要なときに使います
- `check.sh`: シェル設定、リンク元、Ghostty 設定を検証するスクリプト
- Neovim: `config/nvim/` を編集すると `~/.config/nvim` に反映されます
- `prompts/`: AI assistant 用の汎用プロンプト、作業方針、質問票

## 使い方

### 対話式セットアップ

```sh
./setup.sh
```

Ubuntu 26.04 Desktop の一括セットアップ、設定ファイルのリンク、LaTeX の追加、一括セットアップと LaTeX の両方から選べます。実行予定を確認し、`y` を入力して適用します。設定ファイルのリンクはすでにツールを導入済みの端末でも使えます。

### Ubuntu 26.04 Desktop にまとめてセットアップ

clone 済みなら、リポジトリ内で次のコマンドを実行します。

```sh
./bootstrap.sh
```

Git のない新規マシンでは、clone からまとめて実行できます。

```sh
sudo apt-get update && sudo apt-get install -y git ca-certificates && git clone https://github.com/Nyayuta1060/dotfiles.git "$HOME/dotfiles" && "$HOME/dotfiles/bootstrap.sh"
```

Zsh、Starship、eza、lazygit、Ghostty、Fcitx5 と Mozc、日本語フォントなどを apt で導入します。
Neovim や Typst の補助ツールは mise で揃え、Zed は未導入なら公式インストーラを実行します。
パッケージ導入時には sudo のパスワードを求められることがあります。
導入するパッケージとリンク先は `./bootstrap.sh --dry-run` で確認できます。

Ghostty の起動シェルとシェル統合が未指定なら、Ghostty で Zsh を使う設定を作ります。
すでに指定がある場合は、その設定を `config.local` に引き継ぎます。
旧版が作った `command = /bin/bash` の1行だけの `config.local` は、`./bootstrap.sh` の再実行で退避して Zsh 設定に切り替えます。
ほかの内容を含む `config.local` はそのファイルを使います。
Ghostty のユーザーサービスが動いていれば、bootstrap の最後に設定の再読み込みを依頼します。
手動で起動した Ghostty では、`Ctrl+Shift+,` で設定を再読み込みしてから新しいタブを開いてください。
Ubuntu のログインシェルや入力メソッドの選択、GitHub などのログイン、ROS やプロジェクトごとのランタイムは必要に応じて設定します。
Neovim のプラグインは初回起動時に取得します。

### 設定ファイルだけをリンク

```sh
./install.sh
```

このコマンドはパッケージを入れません。ツールがなくても設定はリンクされ、シェルの初期化は利用できるツールに合わせて行われます。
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

### LaTeX を追加する

普段は Typst を使い、LaTeX が必要になったら Ubuntu 26.04 で次を実行します。

```sh
./setup-latex.sh --dry-run
./setup-latex.sh
```

Ubuntu の TeX Live パッケージから LuaLaTeX、`latexmk`、和文クラス `jlreq` と和文フォントを導入します。新規の和文プロジェクトでは、リポジトリのルートからテンプレートをコピーしてビルドできます。

```sh
cp -r templates/latex-ja ../latex-project
cd ../latex-project
latexmk main.tex
```

プロジェクト内の `.latexmkrc` で LuaLaTeX を指定し、PDF は `build/main.pdf` に出力します。既存プロジェクトや提出先のテンプレートでは、指定されたエンジンとビルド手順に従ってください。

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

## Starship のプロンプト

`./install.sh --only starship` でプロンプトの設定だけを反映できます。
ホスト名は SSH 接続中だけ表示し、5 秒以上かかったコマンドの実行時間を表示します。

## ディレクトリ移動

`up` でひとつ上へ、`up 3` で3階層上へ移動します。直前の場所へ戻るには `cd -` を使えます。
よく使うディレクトリへ直接移動したいときは、zoxide の `z 名前の一部` が使えます。

## fzf と Git

zsh の `Ctrl-T` でファイルやディレクトリをプレビューしながらコマンド行に挿入し、`Alt-C` でディレクトリを選んで移動します。`fd` または Ubuntu の `fdfind` があれば `.git` を除いて候補を探し、どちらもなければ fzf 標準の検索を使います。`Ctrl-R` は Atuin が入っていれば Atuin で履歴を検索します。

Git は `zdiff3` でコンフリクトの共通祖先を表示します。`delta` があれば差分の表示に使い、なければ通常のページャーに戻ります。既存の `~/.gitconfig` から共通設定だけ読み込む場合は、`config/git/dotfiles.gitconfig` を `~/.gitconfig.dotfiles` にリンクして `git config --global --add include.path .gitconfig.dotfiles` を１回実行します。

`git fetch` は削除済みブランチのリモート追跡参照を整理します。`git pull` は現在のブランチをそのまま先に進められる場合に更新します。エディタでコミットメッセージを書くときは、ステージした差分を確認できます。

Git リポジトリ内で `lazygit` を実行すると、差分を確認しながら行単位でステージできます。

## mise で CLI を揃える

インストーラは `fd`、`delta`、Neovim、Tree-sitter CLI、Tinymist のバージョンを定義したファイルを `~/.config/mise/conf.d/` にリンクします。そのうち `fd` と `delta` だけ導入する場合は次のコマンドを実行します。

```sh
mise install fd delta
```

`fzf` や `batcat`、`eza` は既存のパッケージを使えます。Node のバージョンは各プロジェクトの `mise.toml`、pnpm のバージョンは `package.json` の `packageManager` で管理できます。

## 依存ツールの目安

すべて必須ではありません。インストール済みのものだけ読み込みます。

- shell: `bash`, `zsh`
- シェル補助ツールは `atuin`、`mise`、`zoxide`、`direnv`、`fzf`
- CLI ツールは `eza`、`bat` または `batcat`、`rg`、`fd` または `fdfind`、`btm`、`delta`、`nvim`
- runtimes: `pyenv`, `pyenv-virtualenv`, `nvm`, `cargo`
- development: `gh`, `ros-jazzy`, `colcon-argcomplete`

## 設定の検証

```sh
./check.sh
```

Zsh と Ghostty の検証は、対応するコマンドが見つかった場合に実行します。

セットアップ済みの端末では、同じコマンドに `--installed` を付けると実際のリンク先、
Ghostty の起動設定と呼び出し元のシェル、Atuin の設定、CLI の導入状況を確認できます。

```sh
./check.sh --installed
```

設定の適用やパッケージの導入は行いません。リンク切れ、設定のエラー、対象ツールの不足があれば非ゼロで終了します。

## 復元

退避されたファイルを戻す場合は、対象のシンボリックリンクを削除してからバックアップを元の名前に戻します。

```sh
rm ~/.bashrc
mv ~/.bashrc.dotfiles-backup-YYYYmmddHHMMSS ~/.bashrc
```
