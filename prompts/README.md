# prompts

AI assistant に渡す汎用プロンプトや作業方針を置く場所です。

ここには、プロジェクトに依存しない個人の作業スタイル、レビュー観点、説明の好み、禁止事項などを置きます。

## Files

- `general.md`: 汎用の作業方針。普段使いの assistant に渡す前提の文章です。
- `code-review.md`: コードレビュー用。重大な問題、保守性、テスト不足を優先して見ます。
- `design.md`: 設計相談用。保守性、実用性、安全性を軸に案を比較します。
- `git.md`: Git 操作、commit、push、履歴操作に関する方針です。
- `environment.md`: この作業環境の前提情報です。
- `debug.md`: デバッグ用。事実、推測、未確認事項を分けて原因を絞ります。
- `research.md`: 調査用。一次情報や公式情報を優先し、根拠と不確実性を分けます。
- `writing.md`: 文章作成、校正用。正確さ、読みやすさ、論理の通りを優先します。
- `interview.md`: 方針を育てるための質問票です。回答をもとに `general.md` を更新します。

## Usage

通常は `general.md` を前提として渡し、用途に応じて個別テンプレートを追加します。Git 操作を含む場合は `git.md`、このマシン上の作業前提が必要な場合は `environment.md` も併用します。

例:

```text
prompts/general.md と prompts/code-review.md の方針に従って、この diff をレビューしてください。
```

## Keep Out

- API key、token、password
- 公開したくない非公開プロジェクト固有の内部情報
- 不要な個人情報や連絡先
- その場限りのタスク依頼
