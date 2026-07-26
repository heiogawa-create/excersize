# auto-post-system

Instagram・Threads・note・Substackへ向けた、ジャンルを問わない汎用的な自動投稿エンジンです。画像/動画やキャプションはあなた自身の `content/*.yml` で管理し、このリポジトリはAPI連携・重複防止・キュー管理・スケジュール選定だけを担当します。特定のジャンルやアカウントに紐づくコンテンツ・運用データは一切含まれていません。

## できること

- **Instagram**: Graph APIでカルーセル/単一画像投稿・リール投稿を自動化（安全なドライラン付き）
- **Threads**: 承認済みテキストを朝・夜のスロットで自動投稿
- **note**: 非公式ログイン自動化（Playwright）で、承認済み記事を**下書き保存のみ**自動化
- **Substack**: 下書き作成APIで、承認済み記事を**下書き保存のみ**自動化（自分のPCから実行）
- **Amazonアソシエイトリンク自動挿入**（任意機能）: `amazon_links: true` を明示した記事だけ、内容に合った商品リンクを開示文付きで自動挿入（`AMAZON_ASSOCIATE.md`）
- **週次分析**: リーチ・視聴維持率・リンクタップの3指標だけをルールベースで集計し、GitHub Issueへレポート

## 重要な注意事項（必ずお読みください）

1. **note連携は非公式のログイン自動化です。** `note_cli.py` はPlaywrightでnote.comへブラウザ操作でログインし、下書きを保存します。note公式APIではなく、note.comの利用規約・ボット対策の変更により動作しなくなる可能性や、利用規約上のリスクが生じる可能性があります。**この機能を有効化して使用するかどうかは、購入者ご自身の判断と責任でお願いします。** 詳細は `NOTE_AUTOMATION.md` を参照してください。
   - `note_longform.py` は本文が4,000〜5,000文字（既定値）の範囲に収まっているかを**検証するだけ**です。内容の自動生成・水増しは一切行いません。記事本文は全文をご自身で執筆・編集してください。
2. **SubstackはCloudflareのbot対策により、GitHub Actions（データセンターIP）からの完全自動化ができません。** `substack-draft.yml` の定期実行（`schedule`）は無効化してあり、`workflow_dispatch`（手動トリガー）での下書き保存のみに対応しています。安定して使うには、`scripts/save_substack_draft_local.py`（または `save_substack_draft.bat`）で自分のPC・自宅回線から実行してください。詳細は `SUBSTACK_AUTOMATION.md` を参照してください。
3. Instagram/Threadsの投稿もInstagram利用規約・Meta Platform Termsの範囲内でご利用ください。ジャンルによっては薬機法・景品表示法など各種法令の順守が必要です。

## 安全設計

- 手動実行の初期値はドライラン。定期実行は、確認済みの `ready` ストックだけを自動投稿
- 実投稿前に投稿先アカウントをGraph APIで照合（`EXPECTED_INSTAGRAM_USERNAME` / `EXPECTED_THREADS_USERNAME` が未設定だと検証は失敗し、誤ったアカウントへは投稿されません）
- 投稿ごとの固有マーカー（`MARKER_PREFIX` で始まる一意のID）を直近投稿と照合し、重複投稿を防止
- 投稿成功後はキューを `published` に更新し、GitHubへ状態を保存
- アクセストークンやCloudinary情報は `.env` / GitHub Secretsで管理
- 実行ログと生成画像をGitHub ActionsのArtifactへ保存
- noteは公開・投稿ボタンを一切クリックしないコードガード付き（下書き保存のみ）
- Substackは下書き作成APIだけを呼び出し、公開・配信系のAPIはコード上に存在しません

## セットアップ手順

### 1. Meta Graph APIの準備

1. [Meta for Developers](https://developers.facebook.com/) でアプリを作成し、Business Login for Instagram（`graph.instagram.com` 経由）を設定します。
2. 投稿権限 **`instagram_business_content_publish`** を含む長期アクセストークンを発行します（`instagram_business_basic` やコメント・メッセージ管理権限だけではフィード投稿できません）。
3. InstagramプロアカウントID（ビジネスまたはクリエイター）を控えます。
4. Threadsも使う場合は、同じMetaアプリでThreads APIを設定し、`threads_basic` と `threads_content_publish` を含む別トークンとThreads User IDを発行します。
5. [Cloudinary](https://cloudinary.com/) の無料アカウントを作成し、Cloud name / API Key / API Secret を控えます（Instagramは画像を外部URLから取得するため、Cloudinaryで一時的に公開URLを発行します）。

### 2. GitHub Secrets / Variables登録

リポジトリの `Settings → Secrets and variables → Actions` を開きます。

**Repository secrets**

| Secret | 内容 |
|---|---|
| `INSTAGRAM_ACCESS_TOKEN` | 長期アクセストークン |
| `INSTAGRAM_ACCOUNT_ID` | InstagramプロアカウントID |
| `CLOUDINARY_CLOUD_NAME` | Cloudinary cloud name |
| `CLOUDINARY_API_KEY` | Cloudinary API key |
| `CLOUDINARY_API_SECRET` | Cloudinary API secret |
| `THREADS_ACCESS_TOKEN` | Threads APIアクセストークン（Threadsを使う場合） |
| `THREADS_USER_ID` | ThreadsユーザーID（Threadsを使う場合） |
| `NOTE_STORAGE_STATE_B64` | note非公式ログイン状態（`NOTE_AUTOMATION.md` 参照。noteを使う場合） |
| `SUBSTACK_STORAGE_STATE_B64` | Substackログイン状態（`SUBSTACK_AUTOMATION.md` 参照。任意） |

**Repository variables**

| Variable | 内容 |
|---|---|
| `EXPECTED_INSTAGRAM_USERNAME` | あなたのInstagramユーザー名（@なし）。安全確認用で、未設定だと実投稿できません |
| `EXPECTED_THREADS_USERNAME` | あなたのThreadsユーザー名（@なし。Threadsを使う場合） |
| `CLOUDINARY_FOLDER` | 画像アップロード先フォルダ名（任意。未設定ならルート） |
| `SUBSTACK_PUBLICATION_URL` | 複数publicationを持つ場合のみ指定（任意） |
| `AMAZON_ASSOCIATE_TAG` | Amazonアソシエイトタグ（任意。`AMAZON_ASSOCIATE.md` 参照。未設定なら何も挿入されません） |
| `INSTAGRAM_AUTO_POST_PAUSED` / `REELS_AUTO_POST_PAUSED` / `THREADS_AUTO_POST_PAUSED` | `true` で該当の定期実行を緊急停止（ドライランに切り替え） |

### 3. Actionsの有効化と初回確認

各ワークフローは `Actions` タブから手動実行できます。

1. `Actions → Instagram auto post → Run workflow` を `Mode: verify` で実行し、権限・投稿先アカウントを確認
2. `Mode: dry-run` で画像とリクエスト内容を確認（Artifactへ生成画像とログが保存されます）
3. 問題がなければ `Mode: publish` でテスト投稿、その後は定期実行に任せる
4. Threadsも同様に `verify → dry-run → publish` の順で確認
5. noteは `NOTE_AUTOMATION.md`、Substackは `SUBSTACK_AUTOMATION.md`、Amazonアソシエイトリンクは `AMAZON_ASSOCIATE.md` の手順に従ってセットアップ

## ローカル準備

```bash
python -m venv .venv
source .venv/bin/activate
pip install -r requirements-dev.txt
pip install -e . --no-deps
cp .env.example .env
```

`.env` に実際の値を入力します（`.gitignore` で除外され、GitHubへは送信されません）。日本語画像の生成にはNoto Sans CJKを推奨します（Ubuntuでは `sudo apt-get install fonts-noto-cjk`）。

## コンテンツの追加

`content/posts.yml`（Instagram）・`content/threads.yml`（Threads）・`content/note_posts.yml`（note）・`content/substack_posts.yml`（Substack）・`content/reels.yml`（リール）を編集します。各ファイルの先頭コメントにスキーマを記載しています。大きめのストックは `content/posts.d/*.yml` のようなフラグメントファイルに分割でき、自動でマージされます。

ステータスの意味は共通です。

- `draft`: 下書き。自動投稿されない
- `ready`: 投稿可能
- `paused`: 一時停止
- `published` / `draft_saved`: 処理済み。自動投稿されない

画像は `image_path`（単一）または `image_paths`（カルーセル、2〜10枚）で指定します。指定しない場合、`BRAND_NAME` などの環境変数を使ったブランドテンプレート画像が自動生成されます。独自画像を使う投稿は `image_has_text: true` を明示してください（`IMAGE_TEXT_POLICY=required` が既定です）。

投稿の重複防止に使う `marker` は、`MARKER_PREFIX`（既定 `POST`）で始まる一意の英数字文字列にしてください。

## 投稿順の自動選定

`scripts/select_scheduled_content.py` が、日付ベースの選定ロジックを一元管理します。

```bash
python scripts/select_scheduled_content.py instagram
python scripts/select_scheduled_content.py threads --slot morning
python scripts/select_scheduled_content.py note
```

`content/scheduled_content.yml` で特定の日付に特定のidを固定でき（省略時は先頭から`ready`なものを順番に選択）、`excluded_ids` で自動選定から除外するidを指定できます。各ワークフローの定期実行はこのスクリプトを呼び出します。

### タイムゾーンについて

このリポジトリの定期実行（`.github/workflows/*.yml` の `cron`）と日付ベースの選定ロジックは、**デフォルトで日本時間（JST / Asia/Tokyo）基準**でスケジュールされます。変更する場合は以下を編集してください。

- 各ワークフローの `schedule.cron`（UTC表記。JSTからの逆算が必要です）
- `content/scheduled_content.yml` の `timezone`（`scripts/select_scheduled_content.py` が参照）
- `note-draft.yml` / `substack-draft.yml` の `env.TZ`
- `src/auto_post_engine/threads_cli.py` などコード内の `ZoneInfo("Asia/Tokyo")`

## Instagramリール

2〜10枚の確認済み画像から、Instagram向け縦型MP4を自動生成します（外部の画像/動画生成APIは使いません）。`content/reels.yml` の `source_post_id` で元カルーセルの画像を再利用するか、`slides:` で専用の画像・見出しを指定します。ナレーション（`narration_voice: female`）を使う場合、CI実行時に `scripts/install_mei_voice.py` がCC BY 3.0ライセンスのHTS Voice「Mei」をダウンロードします（詳細はスクリプト内コメントを参照）。

```bash
python -m auto_post_engine.reel_cli --dry-run --reel-id example-001-reel
```

## Threads

```bash
python -m auto_post_engine.threads_cli --dry-run --slot morning
python -m auto_post_engine.threads_cli --verify-credentials
```

## 週次分析

毎週日曜20:15（日本時間）に、前週7日間のリーチ→フォロー転換率・リール平均視聴維持率・プロフィールリンクタップを集計し、GitHub Issueを自動作成します。InstagramアクセストークンにInsights取得権限（`instagram_business_manage_insights`）が必要です。

```bash
python -m auto_post_engine.analytics_cli --dry-run
```

## テスト

```bash
pytest
```

このリポジトリにはコンテンツ固有のテストは含まれていません。`tests/` にあなた自身のコンテンツ・運用に合わせたテストを追加してください（`content-validation.yml` が自動実行します）。

## 注意

- Instagram利用規約、Meta Platform Terms、広告・PR表示、各アフィリエイトサービスの規約を守ってください。
- アクセストークンには期限があります。失効時はGitHub Secretを更新してください。
- Graph APIバージョン変更時は `GRAPH_API_VERSION` と実装をMeta公式ドキュメントで再確認してください。
- 医療・金融など専門的な判断が必要なジャンルで使う場合は、公開前に必ず人が内容を確認してください。
