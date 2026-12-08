# Claude work history

Newest first. One entry per finished task (see CLAUDE.md → Work history).

### 2026-12-08 — Website says free or sale
- `docs/index.html` (new Free / Sell / Find tiles), wording in `docs/post.html` and `docs/privacy_policy.html` header. No policy text change. Pushed to `main` (live via GitHub Pages).

2026-12-08 — Release 1.5.10+18 (prepared, not tagged)
- Bumped `pubspec.yaml` to `1.5.10+18`; added `1.5.10` entry to `app_release.dart` with `c1510a–c` strings in both ARB files; `flutter gen-l10n` run. `flutter analyze` info-only, `flutter test` 564 pass, 1 skipped.
- Not committed, tagged or pushed. Pending: commit, tag `v1.5.10`, push. Privacy/terms untouched (already current).

### 2026-12-08 — Free / For Sale filter and badges
- All / Free / For Sale switch on Home and category screens (`price_filter.dart`, `price_filter_switch.dart`, server filter `forSale`); green "Free" / blue price badge (`price_badge.dart`) on cards and detail. No DB or privacy/terms change.
- Fixed: a post edited into the filter now appears live, in date order. Tests: `price_filter_test.dart` (unit + widget); 564 pass, 1 skipped. Commit `8d39785`, not pushed or released.

### 2026-12-08 — planner / coder / tester / release agents
- Added `planner.md`, `coder.md`, `release.md`, replaced `tester.md` in `.claude/agents/`; added "Agents" section to `CLAUDE.md`.
- Removed `flutter-developer.md` (duplicate of `coder`). Not committed (user asked).

### 2026-12-08 — Project agents
- Added 5 subagents in `.claude/agents/`: `flutter-developer`, `tester`, `code-reviewer`, `supabase-expert` (told to only read the live DB), `legal-sync`.

### 2026-12-08 — Items can be listed for sale with a price
- Add/Edit form: Free or For Sale + price in Rs; price on cards and detail, "I Want to Buy" button, sell/sold wording in chat. Payment is outside the app. Sold items don't count as donations.
- New column `posts.price` (null = free): `supabase/posts_add_price.sql`. Privacy policy + terms updated (Dec 8, 2026); no Data safety change. 523 tests pass.
- Column added to the live PAO database (migration `posts_add_price`). Pending: not pushed or released. Old app versions show priced posts as free.

### 2026-11-22 — App Links domain verification (assetlinks.json)
- Play Console Deep links showed "domain not verified" because `assetlinks.json` must be at the root of `shahabmustafa.github.io`, not under `/PAO/`.
- Created user-site repo `Shahabmustafa/Shahabmustafa.github.io` (main, commit pushed) with `.well-known/assetlinks.json` (3 SHA-256 fingerprints from Play Console), `.nojekyll`, README.
- Pending: user must enable Pages there (Settings → Pages → main / root), then "Recheck verification" in Play Console; users need app update.

### 2026-10-08 — Release 1.5.9+17 (shared post links)
- Bumped `pubspec.yaml` to `1.5.9+17`, commit `44b1c66`, pushed `main` + tag `v1.5.9`.
- GitHub Actions run 37787930432 succeeded → AAB uploaded to Play production; Pages deploy also succeeded (`post.html` live).
- In-app version history (`app_release.dart`) not updated.

### 2026-10-08 — Shared post links open the post in the app
- Share now sends `https://shahabmustafa.github.io/PAO/post.html?id=<id>`; `docs/post.html` forwards to the app (`com.pao.pao://post?id=`) or the Play Store. Handler: `lib/core/deep_links/post_links.dart` (`app_links`), wired in `main.dart` + `dashboard_screen.dart`, intent filters in `AndroidManifest.xml`.
- Available post → detail screen; given-away / deleted post → Home tab + toast (`postLink*` ARB strings). Waits for login/dashboard on cold start. Tests: `test/widget/post_links_test.dart` (519 pass).
- Shipped in 1.5.9. Optional: `assetlinks.json` at `shahabmustafa.github.io/.well-known/` (needs a `Shahabmustafa.github.io` repo) to skip the browser hop.

### 2026-10-08 — Hide request buttons on own / given-away posts
- Product detail: the owner no longer sees a bottom button ("Mark as Given" removed; items are still given by accepting a request in chat), and a given-away post shows no "Give Me" to others. `product_detail_screen.dart`, `product_detail_provider.dart`.
- Removed unused `markAsGiven*` / `yesGiven` ARB strings + regenerated l10n; tests updated in `product_owner_actions_test.dart`. 512 tests pass.

### 2026-10-07 — Keep privacy policy & terms in sync with features
- Added a CLAUDE.md rule: after every feature, check whether it affects the privacy policy/terms and update all copies (`docs/privacy_policy.html`, `PAO_Privacy_Policy.txt`, in-app `privacy*`/`terms*` ARB strings, `docs/terms.html`, `docs/delete-account.html`) plus the "Last updated" date, and flag Play Console Data safety changes.

### 2026-10-07 — CLAUDE.md, work history and /release skill
- Added `CLAUDE.md`, this history file (imported into every session) and the `/release` skill (`.claude/skills/release/SKILL.md`).

### 2026-10-07 — Release 1.5.7+15 (first automated Play release)
- Committed the pending home redesign: category sections (`home_sections_provider.dart`), new `category_products_screen.dart`, l10n strings, updated `home_widgets_test.dart`. Commit `267b3e7`.
- Bumped `pubspec.yaml` to `1.5.7+15`, pushed tag `v1.5.7` → GitHub Actions run 37622056178 succeeded; AAB uploaded to Play production, Play auto-submitted it for review (submission 17, 5:45 PM); the brief "Not yet sent for review" status was just pre-review quick checks. No manual Play Console step is needed per release.
- Before release: `flutter analyze` (info-only), `flutter test` all 511 passed.
- Pending: `app_release.dart` version history not updated since 1.5.3.

### 2026-10-07 — Auto-publish to Google Play on tag
- Added `.github/workflows/play-release.yml` (commit `36b0f5b`): on `v*` tag, checks tag = pubspec version, builds signed AAB, uploads to Play production via `r0adkll/upload-google-play`. Manual run allows choosing the track.
- Created Google Cloud service account `github-play-publisher@pao-app-293f0.iam.gserviceaccount.com`, invited it in Play Console with release permissions.
- Added 7 GitHub Actions secrets: `ENV_FILE`, `GOOGLE_SERVICES_JSON`, `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_PASSWORD`, `ANDROID_KEY_ALIAS`, `PLAY_SERVICE_ACCOUNT_JSON`.

## Earlier (from git log, before this history existed)
- 2026-10-06 — 1.5.6+14: keep saved profile name/photo on Google sign-in, fit nav labels.
- 2026-09-27 — 1.5.5+13: Google sign-in/sign-up, notification reply and chat crash fixes, faster start-up; restored single-token push registration.
- 2026-09-26 — About screen with version history, onboarding, chat safety, offline chat media, privacy policy update, GitHub Pages home page.
- 2026-09-22…24 — Realtime chat/requests/posts, pagination, push notifications, chat redesign, photo/video/voice messages, donors tab, Hive caching.
- 2026-09-19 — English/Urdu localization, password-reset screen, unit/widget/integration tests.
