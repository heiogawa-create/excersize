# note自動下書き保存

この機能は、`content/note_posts.yml` のうち `status: ready` になっている記事を、1回の実行につき1本だけnoteへ入力し、**公開せず下書き保存**します。

> **重要な注意事項**: この機能はnote.comへの非公式なログイン自動化（Playwrightによるブラウザ操作）です。note公式のAPIではありません。note.comの利用規約・ボット対策の変更により、突然動作しなくなる可能性や、利用規約上のリスクが生じる可能性があります。この機能を有効化して使用するかどうかは、**利用者ご自身の判断と責任**でお願いします。

下書き本文は、改行・空白を除いて4,000〜5,000文字（`NOTE_MIN_CHARACTERS`／`NOTE_MAX_CHARACTERS` で変更可能）であることをチェックします。範囲外の場合は保存を安全に中止し、手動での編集を求めます（内容を自動生成して水増しすることはありません）。保存に成功したときは、実際にnoteへ入力した本文を `content/note_posts.yml` へ残します。

## 安全ルール

- 公開ボタン・投稿ボタンは絶対に押しません（コード側でも禁止語のボタンをクリックしないガードがあります）。
- `draft` の記事は処理しません。
- `publish_on` が未来日の記事は処理しません。
- 下書き保存の成功を画面上で確認できた記事だけ `status: draft_saved` へ変更します。
- 対象がなければ何もせず正常終了します。
- noteの画面構成が変わり、下書き保存ボタンを特定できない場合は、何もクリックせず失敗終了します。
- パスワード・Cookie・Base64値は、ログ・スクリーンショット・コミットへ出力しません。
- 文字数が範囲外の記事は自動で調整せず、安全停止して手動編集を求めます。

## ログイン方式

推奨は `NOTE_STORAGE_STATE_B64`（Windowsで作成したログイン状態）です。

- `NOTE_STORAGE_STATE_B64` が登録されていれば、**NOTE_EMAIL／NOTE_PASSWORDより優先して**使用します。
- noteはCAPTCHAや自動ログイン対策により、メール＋パスワードの自動ログインが失敗することがあります。Google・X・Appleログインや二段階認証を使っている場合も、この方式が必須です。

## 1. WindowsでNOTE_STORAGE_STATE_B64を作る

### 1-1. リポジトリを用意する

1. GitHubのリポジトリページを開きます。
2. 緑色の `Code` ボタン → `Download ZIP` を押します。
3. ダウンロードしたZIPを右クリック → `すべて展開` で展開します。
4. 展開したフォルダを開きます。

※ 事前にPython 3.11以上のインストールが必要です。<https://www.python.org/downloads/> からインストールし、「Add python.exe to PATH」へ必ずチェックを入れてください。

### 1-2. セットアップを実行する

**かんたんな方法（推奨）**: フォルダ直下の `setup_note_storage_state.bat` をダブルクリックします。

または、フォルダでPowerShellを開いて次を実行します。

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\setup_note_storage_state.ps1
```

スクリプトが自動で行うこと:

- Python仮想環境（`.venv`）の作成
- PlaywrightとChromiumブラウザのインストール
- 画面表示ありのブラウザ起動とnoteログイン画面の表示

### 1-3. noteへログインしてEnter

1. 開いたブラウザで、普段と同じ方法でnoteへログインします（Google・メール・X・Apple、CAPTCHA、二段階認証すべて可）。
2. ログイン後、noteのトップページなど通常画面が表示されたことを確認します。
3. 黒い画面（PowerShell）へ戻り、Enterを押します。

Enterを少し早く押しても大丈夫です。リダイレクトが終わるまで自動で待ち、確認できるまで最大5回まで再確認できます。ログイン完了の判定は、URLだけでなくnoteの認証Cookieやログイン後にだけ表示される要素も組み合わせて行います。

### 1-4. GitHub Secretへ登録する

成功すると `NOTE_STORAGE_STATE_B64` の値が**自動でクリップボードへコピー**されます。

1. GitHubのリポジトリページで `Settings → Secrets and variables → Actions` を開きます。
2. `New repository secret`（既にある場合は `NOTE_STORAGE_STATE_B64` の `Update`）を押します。
3. Name: `NOTE_STORAGE_STATE_B64`
4. Secret欄へ `Ctrl+V` で貼り付けて保存します。

生成物（`.secrets/` フォルダ内のJSON・テキスト・ブラウザプロフィール）はログイン情報そのものです。Gitには追加されない設定になっていますが、チャットへ貼ったり他人へ送ったりしないでください。

### ログイン期限切れになったら

Actionsの実行ログに「NOTE_STORAGE_STATE_B64 login state is expired」等と表示されたら、ログイン状態の期限切れです。もう一度 `setup_note_storage_state.bat` をダブルクリックして新しい値を作り、Secretを `Update` してください（前回のログインが残っていれば、Enter不要でそのまま保存されます）。

## 2. 記事を追加する

### インスタ用ストックから自動生成する

インスタ用ストック（`content/posts.d/*.yml`）から記事を自動生成できます。

```bash
python scripts/build_articles_from_posts.py
```

生成された記事は `content/note_posts.yml` と `content/substack_posts.yml` の両方へ `status: draft` で追加されます。文章を確認・修正してから、下書き保存したい記事だけ `status: ready` へ変更してください。詳細は `SUBSTACK_AUTOMATION.md` を参照してください。

note用の記事は、生成時点で文字数チェックが行われます。4,000〜5,000文字に届かない場合は、その記事のnote側への追加はスキップされます（Substack側は文字数制限がないためそのまま追加されます）。文章を書き足してから `content/note_posts.d/` へ手動で追加してください。

### 手書きで追加する

`content/note_posts.yml` または `content/note_posts.d/*.yml` に追加します。

```yaml
posts:
  - id: example-001
    status: draft
    publish_on: "2026-01-01"
    title: "記事タイトル"
    body: |-
      記事本文をここに入力します（4,000〜5,000文字程度）。
```

内容を確認できたら `status: ready` に変更します。

## 3. 最初はドライラン

1. `Actions → Note draft save → Run workflow`
2. `mode: dry-run`
3. 実行ログで対象記事、タイトル、本文冒頭を確認

ドライランではnoteへアクセスせず、記事の状態も変更しません。

実行ログの `source_body_characters` は元本文の文字数、`body_characters` はnoteへ入力する文字数です。`body_characters` が設定した範囲内であることを確認できます。

## 4. 下書き保存を実行する

同じ画面で `mode: save-draft` を選びます。必要なら `post_id` を指定してください。

成功すると:

- noteの下書き一覧（<https://note.com> → 自分のアイコン → 下書き）へ記事が追加されます
- YAMLの状態が `draft_saved` になります（自動コミット）

失敗した場合、記事の状態は `ready` のまま変わりません。原因調査用にスクリーンショット・HTML・URLがActionsのArtifact（`note-debug-…`）へ保存されます。パスワード欄などは撮影前に消去されます。

## 定期実行

毎日08:30（日本時間）に、`scripts/select_scheduled_content.py note` で選ばれた `ready` 記事を1本だけ下書き保存します。完全自動公開ではありません。noteの下書きを確認し、noteから手動で公開してください。

## ローカル確認（開発者向け）

```bash
pip install -e .
python -m playwright install chromium
python -m auto_post_engine.note_cli --dry-run
python -m auto_post_engine.note_cli --headed --post-id example-001
```

noteの編集画面が変更された場合、`src/auto_post_engine/note_cli.py` の入力欄・保存ボタンのセレクタ調整が必要になることがあります。
