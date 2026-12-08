---
name: release-to-production
description: Cut a new nuCatch release and publish it to the Play Store / App Store — version bump, store screenshot recapture, and the Fastlane production deploy (iOS always submits for App Review). Use when the user asks to release, ship, or deploy the app to production.
---

# Release nuCatch to production

End-to-end pipeline for shipping a new build to both stores. Each stage
builds on the last — don't skip ahead, and don't run the deploy stage
without explicit confirmation (see Stage 4).

## Stage 0 — know the moving parts

- `.agents/rules/version-release-workflow.mdc` — the CHANGELOG.md block format
  and the four-step workflow (git note → version-config.json → commit →
  deploy). Read it before touching CHANGELOG.md; it's the source of truth,
  this skill does not restate its exact block syntax.
- `.agents/rules/fastlane-deployment.mdc` — the lane contract shared by all
  four BOM apps.
- `tool/release/fastlane_common.rb` — Ruby helper shared by both Fastfiles.
  Versions/release-notes default to the **first** `## Released on` block in
  `CHANGELOG.md` (releases are prepended at the top, newest first). **Always
  pass explicit `build_name:`/`build_number:` to every lane this skill runs**
  — never rely on the CHANGELOG default — both as a general safety habit and
  because this file was once bugged (`rindex` instead of `index`, silently
  resolving to the *oldest* release ever recorded; fixed 2026-11-20, commit
  `563901f`). If `check_env`'s "CHANGELOG release: …" line doesn't match the
  block you just wrote, stop and investigate before deploying anything.
- `tool/screenshots/capture.sh` — regenerates the store screenshot sets by
  driving real iOS simulators + Android emulators. Needed only when the UI
  visibly changed since the last capture, or `update_screenshots:true` is
  requested below. Its `read_released_version()` had the exact same bug
  (`grep | tail -n1` instead of `head -n1`), captioning every frame with the
  oldest release's version instead of the newest (fixed 2026-11-20, commit
  `90a7098`). When it starts, check its first log line — `Frames will show
  version …` — matches the block you just wrote in Stage 1 before letting it
  run for real; if it doesn't, stop it immediately (it wastes real
  simulator/emulator time per wrong run) and re-check both this and the
  Ruby helper for the same `tail`/`rindex`-picks-the-oldest-match mistake.
- `docs/DEPLOYMENT.md`, `docs/STORE_KEYS_SETUP.md` — credential/signing setup
  if `check_env` fails.

Never run the deploy stage as a side effect of something else — deploying
publishes to real stores and (on iOS) submits for human App Review. Only do
it when the user explicitly asks to release/ship/deploy/publish.

## Stage 1 — cut the release (version bump)

Follow `.agents/rules/version-release-workflow.mdc` Steps 1–3:

1. Read the current top block of `CHANGELOG.md` for the last build numbers.
2. Prepend a new block: bump both platforms' Build Number by 1 (Version
   string stays unless there's a real version change), write a release note
   that actually describes what shipped (check `git log` since the last
   release block's commit if unsure), and fill in every sub-section exactly
   per the rule's format — Command for copilot, Brief for Store (EN+VI,
   lines starting `_ `), the four `flutter build` commands, and the four
   Fastlane commands. Set `update_screenshots:true` on both production lines
   only when Stage 2 is going to run this release (default `false`
   otherwise).
3. Overwrite `.github/config/version-config.json` to match (`releaseNotes`
   mirrors the Brief).
4. `git add -A -- CHANGELOG.md .github/config/version-config.json && git commit`
   with the exact "Command for copilot" line as the message.
5. Verify before moving on:
   ```bash
   (cd android && bundle exec fastlane check_env)
   (cd ios && bundle exec fastlane check_env)
   ```
   Confirm the printed "CHANGELOG release: …" line matches the block you
   just wrote on *both* platforms.

## Stage 2 — recapture store screenshots (only if asked / UI changed)

```bash
tool/screenshots/capture.sh all
```

This is slow — 2 iOS simulators × 2 locales + 2 Android emulators × 2
locales = 8 `flutter drive` runs, each several minutes. Run it in the
background and monitor rather than blocking on it synchronously. Prereqs:
Xcode simulators `iPhone 16 Pro Max` + `iPad Pro 13-inch (M4)` created;
Android AVDs `flutter_emulator` + `Pixel_Tablet` created (`emulator
-list-avds` to check; the script boots/shuts them down itself unless
`KEEP_DEVICES=1`).

After it finishes, read its `report_dimensions` output: any Android frame
flagged `✖ PLAY-REJECT: aspect > 2:1` must be fixed (wrong AVD shape) and
recaptured — Play will reject the upload otherwise.

## Stage 3 — Fastlane preflight (builds/uploads nothing destructive)

Use the **new** build_name/build_number from Stage 1 explicitly in every
command below — never the bare lane name alone.

```bash
(cd android && bundle exec fastlane check_release build_name:<A_VER> build_number:<A_BN>)
(cd ios     && bundle exec fastlane check_release build_name:<I_VER> build_number:<I_BN>)
```

If either fails (version code already used, another iOS version still in
review), stop and report why — don't change the numbers yourself.

Dry-run the Play upload (builds, Play validates, then discards):

```bash
(cd android && bundle exec fastlane deploy_production build_name:<A_VER> build_number:<A_BN> validate_only:true)
```

## Stage 4 — confirm, then deploy

**Stop here and get explicit confirmation before running anything in this
stage**, even if the user already asked for "full deploy" earlier in the
conversation — state exactly which two commands you're about to run (from
the CHANGELOG block's own "Fastlane deploy for Production" lines) and that
iOS always submits for App Review (`submit:true`, never optional). This is
real, largely irreversible, store-facing action: Play Console phased
rollout + Apple review queue, not a local/reversible change.

Once confirmed, run the exact two commands from the new CHANGELOG block:

```bash
(cd android && bundle exec fastlane deploy_production build_name:<A_VER> build_number:<A_BN> update_screenshots:<true|false>)
(cd ios     && bundle exec fastlane deploy_production build_name:<I_VER> build_number:<I_BN> submit:true update_screenshots:<true|false>)
```

Each lane bundles the right `.env` (production Firebase config), runs
`flutterfire_setup` itself, builds, uploads the store "what's new" from the
Brief, and — iOS only — submits for review. If the iOS submission fails
after a successful upload, retry just the submission:

```bash
(cd ios && bundle exec fastlane submit_review build_name:<I_VER> build_number:<I_BN>)
```

## Stage 5 — report

State plainly: what was uploaded (platform, track, version, build number),
whether screenshots were updated, and anything left for the user to do by
hand (e.g. manually releasing the iOS version in App Store Connect once
Apple approves it, unless `auto_release:true` was passed).
