# Marketing / growth idea pipeline

## Pipeline architecture

> **Branch & release lifecycle.** Approved ideas follow `.agents/rules/version-release-workflow.mdc`
> Step 0: each idea gets its own `feature_<keyword>` branch (from the report slug) and its own
> release (patch +1, build +1, test build 1, no staging round), run by `project-manager` →
> `deployer-agent` (the release agent) with `.agents/work-queue.json` as the ledger. Merge, every
> deploy and every push need the user's explicit confirmation, so an idea reaches `done` when its
> ledger item is `done` (the release agent sets `done` + `release` here) — the unattended
> merge/push/deploy steps described below are superseded by that rule.

`project-manager` (`.claude/agents/project-manager.md`) is the entry point for this whole
pipeline now — the daily cycle, `/marketing-review`'s decisions, and `/marketing-implement` all
go through it first. For this pipeline it's a thin relay: it delegates straight to
`marketing-agent` and hands back whatever `marketing-agent` reports, without running its normal
clarify/plan workflow at that level. `marketing-agent` still makes its own separate, normal call
back into `project-manager` to actually implement an approved idea — that's an ordinary nested
requirement, not a loop.

A `marketing-agent` (`.claude/agents/marketing-agent.md`) proposes one idea a day for making
NuCatch better — either a new feature/mechanic tied to its core purpose (faster number reaction,
sharper mental calculation, brain health) or an improvement to something that already exists
(UI, animation, interaction polish, which is valid purely for making the app more fun/impressive
— no cognitive-training angle required) — and, once you approve one, drives it all the way
through implementation and a live store release with no further human checkpoint. This doc is
the spec: schema, lifecycle, operator commands, and the unattended-automation setup.

## Daily cycle (runs at 5am via launchd — see "Automation" below)

1. **Always generate.** Read every past idea in `ideas.json` (especially `reject` entries and
   their `feedback`) and brainstorm several candidates — new-feature and existing-feature-polish
   alike — before picking the single best one on merit, no fixed quota between the two
   categories. A rejection only rules out that specific pitch, not the whole feature it touched.
   If the idea has a concrete visual surface to show (most do), `marketing-agent` also asks
   `ui-ux-agent` for a draft Figma mockup on the baseline file's "Drafts" page (see
   `design/figma.md`) — a pitch aid only, never a substitute for the real `.agents/specs/*.md`
   written later if the idea is actually approved and built. Write the chosen idea up: a dated
   report under `reports/` (including the Figma draft link if there is one, and an "Also
   considered" section for the runners-up), plus a `pending` entry appended to `ideas.json`. This
   happens every day regardless of backlog — ideas stack up.
2. **Always try to dispatch.** Look at every idea with `status: "approve"`. If at least one
   exists, and nothing is currently `inProgress`, pick the highest `priority` (ties → earliest
   `approvedAt`) and run it end-to-end: hand to `project-manager` → implement/build/QA → write a
   new `CHANGELOG.md` release block (auto-bumped build numbers, same version string) →
   `git commit` + `git push` → `fastlane deploy_staging` then `deploy_production` (iOS always
   `submit:true`, plus `auto_release:true` so it goes live the moment Apple approves; store
   screenshots are re-captured and uploaded automatically whenever the release's diff touches
   more than 10% of `lib/design/` + wired-screen lines, otherwise left alone) → mark `done`. If
   QA/build fails twice (project-manager's retry cap) or any release step fails, mark `blocked`
   instead and stop — it does not retry automatically.
   - **Exception: hitting your weekly Claude usage limit mid-implementation never produces
     `blocked`.** `project-manager` treats a ~99% weekly-usage signal as a pause, not a failure —
     it stops cleanly, leaves the idea `approve`/`inProgress: true`, and logs a `usage-paused`
     history entry. The *next* run of this cycle (next day's 5am, or a manual
     `/marketing-implement`) sees that same idea still `inProgress` with a `usage-paused` tag and
     resumes it automatically instead of either double-dispatching it or treating the lock as
     stuck — no human needs to touch anything for this case specifically.
3. **Notify.** A push notification goes out for a newly raised idea, a completed release, or a
   `blocked` run, since nobody is watching this at 5am.

**There is no release-time human gate.** The only checkpoint in the entire pipeline is the
status change you make from `pending` to `approve`. Once you approve something, it ships itself
— implementation, QA, versioning, git push, and both store releases — the next time it's the
highest-priority approved idea in the stack.

## `ideas.json` schema

```json
{
  "id": "2026-12-09-01",
  "date": "2026-12-09",
  "title": "Short idea title",
  "status": "pending | approve | reject | done | blocked",
  "priority": 0,
  "docPath": "docs/marketing-ideas/reports/2026-12-09-01-short-slug.md",
  "feedback": "",
  "inProgress": false,
  "approvedAt": null,
  "figmaDraftUrl": null,
  "release": { "version": "2.8.18", "androidBuild": 106, "iosBuild": 105 },
  "history": [
    { "at": "2026-12-09T05:00:00+07:00", "event": "created" }
  ]
}
```

- `priority` is **0** for `pending`, `reject`, and `done`. It is only meaningful while
  `status: "approve"` — you set it yourself in `/marketing-review` when you approve an idea
  (plain integer, higher = more urgent, no fixed max). If the idea later flips to `blocked`, it
  **keeps** its priority number so it resurfaces at the same urgency once you un-block it.
- `inProgress` is a safety flag so a second same-day run can't double-dispatch an idea that's
  mid-release; it's cleared when the idea reaches `done` or `blocked`.
- `feedback` is where your reject reason goes — the agent reads every rejected idea's feedback
  before proposing anything new, specifically to avoid raising something similar again.
- `release` is only populated once `status` reaches `done`.
- `figmaDraftUrl` is `null` whenever `ui-ux-agent` didn't produce a draft (no baseline file yet,
  or the idea had no visual surface worth drafting) — it's a nice-to-have link, never required.

## Status lifecycle

```
pending --(you approve, set priority)--> approve --(dispatch succeeds)--> done
   |                                        |
   +--(you reject, with feedback)--> reject |
                                             +--(build/QA/release fails twice)--> blocked
                                                        |
                                             (you fix the blocker, flip back to approve)
```

## Reviewing and approving ideas

Run `/marketing-review` any time. It lists every `pending`/`blocked` idea plus the current
`approve` stack ordered by priority, and lets you:
- approve a `pending` idea (you give it a priority number),
- reject a `pending` idea (you give feedback),
- re-prioritize or re-approve a `blocked` idea after you've looked into why it failed.

The skill does all the asking live, in this conversation — once you've answered, it hands the
decision to `project-manager` (as a structured instruction: idea id, decision, the relevant
field), which relays it to `marketing-agent`'s "apply a review decision" step to actually persist
it to `ideas.json`. You can also hand-edit `ideas.json` directly — this is a convenience layer
over the same file, not the only way in.

## Automation (launchd)

- Driver script: `tool/marketing/run_daily.sh` — invokes
  `claude -p "..." --agent project-manager --dangerously-skip-permissions --remote-control "marketing-agent-<date>"`
  from the repo root and logs to `docs/marketing-ideas/logs/`. The prompt is flagged as a
  marketing-pipeline daily-cycle request, so `project-manager` relays it straight to
  `marketing-agent` instead of trying to clarify/plan it itself (see "Pipeline architecture"
  above). Remote Control is always on for this run, so you can watch or step into the 5am session
  live from your phone/companion app under that day's session name if you want to — it doesn't
  change what runs unattended if you don't.
- Schedule: `~/Library/LaunchAgents/com.nucatch.marketing-agent.plist`, fires daily at 5:00am
  local time while this Mac is on and logged in.
- **Pause it:** `launchctl unload ~/Library/LaunchAgents/com.nucatch.marketing-agent.plist`
- **Resume it:** `launchctl load ~/Library/LaunchAgents/com.nucatch.marketing-agent.plist`
- **Run it right now (manual trigger, doesn't wait for 5am):**
  `bash tool/marketing/run_daily.sh`
- **Remove it entirely:**
  `launchctl unload ~/Library/LaunchAgents/com.nucatch.marketing-agent.plist && rm ~/Library/LaunchAgents/com.nucatch.marketing-agent.plist`

### Operational prerequisites

- This Mac must be powered on and logged in at 5am (launchd user agents don't run while logged
  out). If the machine sleeps, `pmset repeat wakeorpoweron MTWRFSU 04:55:00` wakes it just before
  the job fires.
- Codesigning for release builds needs the login keychain unlocked. If the keychain is locked at
  5am, the fastlane step will fail and the idea will land in `blocked` with the reason logged
  under `docs/marketing-ideas/logs/`.
- `.env.fastlane` must stay valid (store credentials, signing config) — `fastlane check_env`
  runs as the first step of every dispatch and blocks (→ `blocked` status) if it fails.

### What "fully automatic" really means here

Once you approve an idea, this pipeline writes code, commits, pushes, and **submits a real
production release to both the Play Store and the App Store — including auto-releasing the iOS
build the instant Apple approves it** — with no further confirmation from you. The only brake in
the whole system is whether you flip an idea's status to `approve` in the first place. Treat that
one action with the same weight you'd give `fastlane deploy_production submit:true`, because
that is, on a delay, exactly what it triggers.
