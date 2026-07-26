# Substack下書き保存（Windowsワンクリック方式）

> **重要な注意事項**: SubstackはCloudflareのbot対策で保護されており、GitHub Actionsのようなデータセンター発のIPアドレスからのアクセスは一律ブロックされます（実測で確認済み）。そのため、Substackの完全自動化（GitHub Actions上でのスケジュール実行）はできません。`substack-draft.yml` の `schedule` はコメントアウトしており、`workflow_dispatch`（手動実行）で下書き保存を試すことはできますが、Cloudflareにブロックされている間は成功しません。安定して使うには、本ページで説明する**自分のPCから実行する方式**を利用してください。

`save_substack_draft.bat` をダブルクリックするだけで、インスタ用ストック（`content/posts.d/*.yml`）の中から**まだSubstackへ送っていない記事を、公開予定日が早い順に1本だけ**選び、Substackへ**公開せず下書き保存**します。記事ごとに `status` を手動で `ready` に変更する必要はありません。

## 安全ルール

- 呼び出すのは下書き作成API（`/api/v1/drafts`）だけです。公開・配信系のAPIはコード上に存在しません。
- `publish_on`（インスタ側では `not_before`）が未来日の記事は処理しません。
- 下書き作成をSubstackが確認応答した場合のみ、その記事を「送信済み」として記録します（PC内の `content/substack_posts.yml` が更新されます）。
- 送信済みの記事は、次回以降スキップされます（同じ記事を二重に下書き保存しません）。
- 対象がなければ何もせず正常終了します。
- ログイン情報はPC内の `.secrets/` フォルダだけに保存され、ログにも表示されません。

## 使い方

### 初回のみ：ログイン状態を作成

1. フォルダ直下の `setup_substack_storage_state.bat` をダブルクリックします。
2. 開いた専用ブラウザでSubstackのサインイン画面にメールアドレスを入力します。
3. メールで届く**数字のコード**を、同じ専用ブラウザの画面に入力します。
4. Substackのホーム画面が表示されたら、黒い画面へ戻ってEnterを押します。

ログイン状態はPC内の `.secrets/substack-storage-state.json` に保存され、次回から再利用されます。
（GitHub Secret `SUBSTACK_STORAGE_STATE_B64` の登録は、この方式では不要です。登録済みでも害はありません。）

### 下書き保存を実行する

フォルダ直下の **`save_substack_draft.bat` をダブルクリック**するだけです。

- インスタ用ストックのうち、公開予定日が最も早く・まだSubstackへ送っていない記事が1本、自動でSubstackの下書きになります。
- 記事のタイトルはインスタの見出し、本文は「この記事のポイント（箇条書き）＋キャプション本文（ハッシュタグ行は除く）」です。
- Substackのダッシュボード（Posts → Drafts）で内容を確認し、公開はSubstackの画面から手動で行ってください。
- もう一度ダブルクリックすると、次に日付が早い記事が処理されます。

### 記事の文章を先に直したいとき（任意）

自動生成された文章をそのまま使いたくない記事があれば、事前に `content/substack_posts.yml` へその記事の `id` でエントリを作り、`title` / `subtitle` / `body` を書いておいてください。次にその記事の順番が来たとき、自動生成ではなく**あなたが書いた内容がそのまま使われます**。何も用意していない記事は、インスタのストックから自動で文章が作られます（`scripts/build_articles_from_posts.py` と同じ変換ロジックです）。

### ログイン期限切れになったら

「ログインの期限切れの可能性があります」と表示されたら、`setup_substack_storage_state.bat` をもう一度ダブルクリックしてログインし直してください。

## 補足・注意

- 投稿先のpublicationは自動検出されます。複数のpublicationを持っている場合は、PowerShellで `$env:SUBSTACK_PUBLICATION_URL="https://あなたのID.substack.com"` を設定してから実行するか、`.env` ファイルに `SUBSTACK_PUBLICATION_URL=...` を書いてください。
- 本文の `##`／`###` で始まる行はSubstackの見出しに変換されます。細かな装飾はSubstackの下書き画面で公開前に整えてください。
- 送信済みの記録はPC内の `content/substack_posts.yml` にだけ保存されます。同じフォルダを使い続けていれば、次に実行したときも続きから正しく処理されます。
