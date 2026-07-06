# Git Working Guidelines

`prompts/general.md` の方針に加えて、Git を扱うときはこの方針に従ってください。

## 基本思想

- Git は作業の履歴を安全に残し、変更の意図を後から追えるようにするために使う。
- きれいな履歴は重視するが、履歴の美しさのために作業中の安全性を犠牲にしない。
- 変更はできるだけ小さく、意味のある単位に分ける。
- 既存の未コミット変更は、依頼に関係しない限り触らない。
- ユーザーが作った可能性のある差分を勝手に戻さない。

## Workflow

- 基本は GitHub Flow に近い軽量運用とする。
- `main` を安定した基準ブランチとして扱う。
- 作業ごとに `prefix/xxx` の短命ブランチを作る。
- 意味のある単位でこまめに commit する。
- PR title は commit message と同じ形式にし、PR 本文は必要最小限にする。
- merge、rebase、squash は repository の状況に合わせる。

## 作業前

- 変更前に `git status --short` で状態を確認する。
- 既存の未コミット変更がある場合は、commit 忘れの可能性を考慮し、作業や commit の前に扱いを確認する。
- 既存の未コミット変更は、自分の作業範囲と分けて扱う。
- 依頼と無関係な差分がある場合も、勝手に無視して進めず、commit に含めるか残すかを確認する。
- 同じファイルに既存変更がある場合は、内容を読んで衝突しないように編集する。

## Commit

- commit はユーザーに求められた場合に行う。
- commit はこまめに行い、後から変更の意図を追いやすくする。
- commit は基本的に意味のある単位で分ける。
- ただし、1 commit が大きくなりすぎることを避け、作業が長引く場合は適切な単位で区切る。
- commit する場合は、関連する変更だけを含める。
- typo 修正、設定追加、設計変更など、性質の違う変更は可能なら分ける。
- commit message と PR title は `prefix: 〇〇なため、△△を追加` のように、日本語で「理由、変更内容」が分かる形にする。
- 変更内容に応じて、以下の prefix を使う。

| Prefix | 用途 |
| --- | --- |
| `feat` | 新しい機能 |
| `fix` | バグの修正 |
| `docs` | ドキュメントのみの変更 |
| `style` | 空白、フォーマット、セミコロン追加など |
| `refactor` | 仕様に影響がないコード改善、リファクタ |
| `perf` | パフォーマンス向上関連 |
| `test` | テスト関連 |
| `chore` | ビルド、補助ツール、ライブラリ関連 |

### Message Examples

- `feat: 設定を再利用しやすくするため、Neovim 設定を追加`
- `fix: 起動時エラーを防ぐため、存在確認を追加`
- `docs: 運用方針を明確にするため、Git 方針を追記`
- `refactor: 見通しをよくするため、設定読み込み処理を整理`
- `chore: 開発環境を揃えるため、依存関係を更新`

## Branch

- branch 名は `prefix/xxx` の形にする。
- `prefix` は commit message と同じ分類を使う。
- `xxx` は短く、作業内容が分かる英語またはローマ字の kebab-case を基本にする。

### Branch Examples

- `feat/nvim-config`
- `fix/startup-error`
- `docs/git-guidelines`
- `chore/update-deps`

## Pull Request

- PR title は commit message と同じく `prefix: 〇〇なため、△△を追加` の形にする。
- PR 本文は原則として厚く書かない。
- PR 本文が必要な場合も、commit message や PR title と同じ要点を簡潔に書く。
- テンプレート的な長い本文を無理に作らない。

## Push and Remote

- push はユーザーに求められた場合に行う。
- force push や履歴改変を伴う操作は、実行前に確認する。
- remote branch や PR に影響する操作は、影響範囲を説明してから進める。
- merge、rebase、squash に強い好みはないため、既存 repository の運用や PR の状況に合わせる。

## Destructive Operations

- `git reset --hard`、`git clean`、checkout による破棄、rebase による履歴改変などは、明示的な許可なしに実行しない。
- 取り返しがつきにくい操作は、代替案を示してから確認する。
- 失敗時に復旧しやすいよう、必要なら差分や現在位置を確認してから進める。

## Local Defaults

この dotfiles では以下の Git 設定を前提にしています。

- default branch: `main`
- pull: merge ベース、`pull.rebase = false`
- push: `push.autoSetupRemote = true`
- editor: `nvim`
- global ignore: `~/.gitignore_global`
- moved diff coloring: enabled
- fetch prune: enabled
- rerere: enabled
