# Amazonアソシエイトのリンク自動挿入（任意機能）

note記事の内容に合ったAmazonアソシエイトの商品リンクを、記事末尾へ自動で挿入する任意機能です。**次の2条件をどちらも満たさない限り、何も起きません（fail closed）。**

1. `AMAZON_ASSOCIATE_TAG`（または`content/amazon_products.yml`の`associate_tag`）にアソシエイトタグが設定されている
2. 対象の記事（`content/note_posts.yml`側のエントリ）に **`amazon_links: true` が明示的に設定されている**

**記事ごとのオプトイン方式です。** キーワードが一致するというだけで、フラグを立てていない記事にリンクが挿入されることはありません。`scripts/build_articles_from_posts.py` でInstagramストックから記事を自動生成する場合も、元のInstagram投稿（`content/posts.yml`）側で`amazon_links: true`にしない限り、生成されたnote記事は対象になりません。

> **重要な注意事項**: Amazonアソシエイトの利用にあたっては、アソシエイトタグの取得、及び[Amazonアソシエイト・プログラム運営規約](https://affiliate.amazon.co.jp/help/operating/agreement)（直リンク以外での商品紹介方法の制限、二重価格表示の禁止など）の遵守は、**購入者ご自身の責任**で行ってください。本機能はリンク生成・開示文挿入の仕組みを提供するのみで、規約遵守を保証するものではありません。

## 仕組み

1. `amazon_links: true` が設定された記事だけを対象にします。
2. `content/amazon_products.yml` の商品カタログ（商品名・キーワード・ASIN）と記事のタイトル・本文を照合します。
3. キーワードがマッチした商品を最大3件（`max_items_per_article` で変更可）選びます。
4. 記事本文の末尾へ「▼ 記事に関連するアイテム」セクションとしてリンクを追記し、必ず開示文（「※Amazonのアソシエイトとして、適格販売により収入を得ています。」）を付けます。

リンクの形式:

- ASINが登録済みの商品 → 商品ページへの直接リンク `https://www.amazon.co.jp/dp/ASIN?tag=あなたのタグ`
- ASINが未登録の商品 → 検索結果リンク `https://www.amazon.co.jp/s?k=キーワード&tag=あなたのタグ`

## セットアップ

### 1. Amazonアソシエイトに登録する

[Amazonアソシエイト・プログラム](https://affiliate.amazon.co.jp/)に登録し、アソシエイトタグ（例: `yourtag-22`）を取得します。

### 2. アソシエイトタグを設定する

どちらか一方で設定できます（環境変数が優先されます）。

- 環境変数 `AMAZON_ASSOCIATE_TAG`（`.env` またはGitHub Repository variable）
- `content/amazon_products.yml` の `associate_tag`

GitHub Actions上で使う場合は、`Settings → Secrets and variables → Actions → Variables` で `AMAZON_ASSOCIATE_TAG` を登録してください（URLに埋め込まれ公開されるため、Secretではなく Variable で構いません）。

### 3. 商品カタログを作る

`content/amazon_products.yml` に商品を追加・編集します。サンプルとして2件（ASIN指定パターンと検索キーワードのみのパターン）が入っているので、ご自身のジャンルに合わせて書き換えるか削除してください。

```yaml
associate_tag: ""   # または環境変数 AMAZON_ASSOCIATE_TAG を使う場合は空欄のまま

max_items_per_article: 3

products:
  - id: example-product
    category: example
    label: "商品名（読者向けの紹介文を含めてOK）"
    asin: ""                       # 未設定なら検索リンクになる
    search_keyword: "検索キーワード"
    keywords: [キーワード1, キーワード2]
```

**特定の商品を薦めたい場合はASINを設定してください。** ASINはAmazonの商品ページURL `https://www.amazon.co.jp/dp/XXXXXXXXXX` の `XXXXXXXXXX` の部分です（商品ページの「登録情報」欄にも記載があります）。ASINを設定すると検索リンクではなく商品ページへの直接リンクになり、クリック率・成約率が上がりやすくなります。

`keywords` に記事のタイトル・本文で使われそうな語を登録してください。マッチした語が多い商品ほど優先して選ばれます。

### 4. 挿入したい記事へ `amazon_links: true` を設定する

カタログを作っただけでは、どの記事にもリンクは挿入されません。`content/note_posts.yml`（または `content/note_posts.d/*.yml`）の該当エントリへ明示的にフラグを立てます。

```yaml
posts:
  - id: example-001
    status: draft
    title: "記事タイトル"
    body: |-
      記事本文...
    amazon_links: true   # この記事だけAmazonリンク挿入の対象にする
```

Instagram用ストックから記事を自動生成する場合（`build_articles_from_posts.py`）は、元のInstagram投稿（`content/posts.yml`）側で `amazon_links: true` を設定しておくと、生成されたnote記事にもそのままフラグが引き継がれます。

## 安全ルール

- **記事ごとのオプトインです。** `amazon_links: true` を明示していない記事は、キーワードが一致してもリンクが挿入されることは一切ありません。
- リンクが挿入されるのは `status: draft` / `ready` の記事だけです。`draft_saved`（下書き保存済み）や公開済みの記事には触れません。
- 挿入後も記事は `draft` のままです。人が内容とリンクを確認して `ready` へ変更するまで、noteへは保存されません。
- 開示文を目印に二重挿入を防ぐため、同じ記事へ何度実行してもリンクが増えることはありません。
- 開示文はステマ規制（景品表示法）とAmazonアソシエイト・プログラム運営規約への対応として必ず挿入されます。削除しないでください。
- カタログファイルが存在しない、アソシエイトタグが未設定、または対象記事に `amazon_links: true` がない場合、挿入処理は何もせず安全にスキップされます。

## 使い方

### 新しく生成する記事に自動で入れる

`python scripts/build_articles_from_posts.py` でInstagram用ストックからnote記事を生成すると、`amazon_links: true` が引き継がれた記事だけ、カタログにマッチした商品リンクが自動で入ります（カタログとタグを設定済みの場合のみ）。Substack記事には入りません。`note-draft.yml` ワークフローも、下書き保存の直前に同じ挿入処理を実行します。

### 既存の下書き記事に入れる

```bash
# まずドライランで、どの記事に何が入るか確認
python scripts/amazon_links.py --dry-run

# 問題なければ実行（content/note_posts.yml が更新されます）
python scripts/amazon_links.py

# 特定の記事だけ
python scripts/amazon_links.py --post-id example-001
```

## 補足

- noteはAmazonアソシエイトのリンク掲載を公式に認めています（他社アフィリエイトは制限があります）。ご自身のジャンル・使用するプラットフォームの規約は事前にご確認ください。
- URLは本文中に単独の行として挿入されるため、noteエディタ上では商品カードとして表示されることがあります。
- 将来的に売上実績がついてProduct Advertising API（PA-API）が使えるようになれば、商品選定の完全自動化へ移行できます。
