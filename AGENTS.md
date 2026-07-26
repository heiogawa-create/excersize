# Agent instructions for `auto-post-system`

These are instructions for an AI coding agent (Claude Code, Codex, etc.) helping
you manage content for this repository. Adjust the specifics (image style,
caption rules, character/brand voice) to your own niche and account before
relying on them — the defaults below are intentionally generic.

## Target

- Set `EXPECTED_INSTAGRAM_USERNAME` / `EXPECTED_THREADS_USERNAME` in `.env`
  (local) or as GitHub repository variables (Actions). These are read from
  the environment, not hardcoded, and posting/verification fails closed if
  they are unset.
- Do not use paid external AI APIs for posting logic itself; image/content
  generation tooling is up to you (this repo intentionally ships without a
  content generator — see the placeholder step in
  `.github/workflows/instagram-post.yml`).

## Required workflow

1. Start from the latest default branch and inspect all queue files,
   including `content/posts.d/*.yml` and `content/threads.d/*.yml`.
2. Use unique Instagram/Threads/note/Substack ids and unique dedupe markers
   (must start with `MARKER_PREFIX`, default `POST`). Never duplicate a
   published or pending item.
3. Put each new batch of content in its own fragment files:
   - `content/posts.d/<post-id>.yml`
   - `content/threads.d/<post-id>.yml`
   - `content/note_posts.d/<post-id>.yml` / `content/substack_posts.d/<post-id>.yml`
4. Keep new entries as `status: draft` until the user explicitly approves them.
5. Approval means: change the approved entries to `status: ready`, validate,
   and merge the PR.
6. "Publish now" means: publish the next approved `ready` item only after
   showing the final preview and a dry-run result.
7. Do not merge a content PR before explicit approval.

## Instagram rules (adjust to your account)

- 1080x1350px images (4:5). Carousel size is free (2-10 images) unless you
  set `required_images` on a post to enforce a fixed count.
- Keep a consistent character/visual style and brand palette across posts
  unless the account intentionally varies it.
- Change background, pose, objects, and scene between slides; do not reuse
  one image across unrelated posts.
- If generating images with text baked in, render backgrounds without text
  first, then composite exact text programmatically to avoid typos.
- Caption: factual, non-misleading claims; disclose affiliate links; add a
  professional-consultation note where relevant to your niche; maximum 5
  hashtags (enforced by the Post model).

## Threads rules

- Add one morning and one evening post for the same theme/date if you use
  both slots.
- Avoid absolute/guaranteed-outcome claims. Maximum 500 characters each
  (enforced by the ThreadPost model).

## Validation before review

```bash
pytest
python scripts/validate_post_bundle.py \
  --post-id <post-id> \
  --morning-id <morning-id> --evening-id <evening-id>   # omit if not pairing with Threads
```

Then show the user the images (if any), Instagram caption/hashtags, Threads
morning/evening text, schedule, and validation output.

## Optional: Amazon Associate links

If you use `content/amazon_products.yml` (see `AMAZON_ASSOCIATE.md`), note
articles generated via `scripts/build_articles_from_posts.py` automatically
get matching product links appended. This is opt-in and a no-op without a
configured catalog/associate tag.
