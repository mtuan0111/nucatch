# NuCatch agent tree

Ten Claude Code subagents (`.claude/agents/*.md`) implementing a feature-build pipeline: plan →
contract → implement → build-gate → verify. Entry point is the `/build-feature` skill
(`.claude/skills/build-feature/SKILL.md`), which dispatches `project-manager`.

## The one rule that shapes everything here

**Chain-of-command, not hub-and-spoke.** `project-manager`, `bff-agent`, `frontend-agent`, and
`flutter-compiler-agent` each hold the `Agent` tool and dispatch their own children directly,
forwarding results back up the chain they were called from. This mirrors `hanoi_tower`'s agent
tree, not `mind_compass`'s (which forbids any agent from dispatching another — if you're
comparing against that sibling project, note the two use genuinely different philosophies, by
design).

`project-manager` is the **only** agent that ever talks to the user directly (including
re-running the `grilling` skill for clarification) — every other agent escalates ambiguity or a
pending manual step *up* its calling chain, never out to the user.

Agents hand off work through **files**, not messages one agent writes to another directly:

| Artifact | Written by | Read by | Path | Committed? |
|---|---|---|---|---|
| Front/back-end contract | `bff-agent` | `frontend-agent`, `backend-agent` | `.agents/handoffs/<slug>-contract.md` | No — gitignored working artifact |
| UI/UX spec | `ui-ux-agent` | `frontend-agent` | `.agents/specs/<slug>-ui-spec.md` | No — gitignored working artifact |
| Android build-issue reference | `deployer-agent` | sonnet / medium | **Release agent** — owns git + release lifecycle: open-branch, merge, backend-deploy, release, close; sole writer of the ledger `.agents/work-queue.json`. Never dispatches agents; deploys/pushes only on user confirmation | First (open branch) and last (merge → release) in every change | Git/ledger/version files only — no app code |
| `android-compiler-agent` | itself (next run), `flutter-compiler-agent` | `docs/build-issues/android.md` | Yes — shared team knowledge |
| iOS build-issue reference | `ios-compiler-agent` | itself (next run), `flutter-compiler-agent` | `docs/build-issues/ios.md` | Yes — shared team knowledge |

## Roster

The **Level** column is each agent's `model`/`effort` frontmatter (real, supported fields).
Planning/implementation agents whose output quality drives everything downstream
(`project-manager`, `frontend-agent`, `backend-agent`) run `opus`/high. Agents executing a
well-defined procedure and classifying the result (`bff-agent`, `ui-ux-agent`, `qa-agent`, the
two platform compiler agents) run `sonnet`/medium. `flutter-compiler-agent` — a narrow,
mechanical, high-volume loop (run on every pass through the pipeline) — runs `haiku`/low. This
keeps token spend proportional to how much a wrong call actually costs.

| Agent | Level | Mission | Dispatched after | Can fix code? |
|---|---|---|---|---|
| `project-manager` | opus / high | Turns a requirement into a cross-layer plan, grilling the user when it's ambiguous | — (entry point) | No — plan only |
| `bff-agent` | sonnet / medium | Defines/revises the front↔back contract; triggers the build gate before QA | `project-manager`'s plan | No — contract doc + dispatch only |
| `frontend-agent` | opus / high | Implements BLoC/navigation/wired-adapter code per `.cursor/rules/working-with-bloc.mdc` | `bff-agent`'s contract (if any) | Yes — `lib/blocs/`, `lib/navs/`, `lib/screens/**/*_wired.dart` |
| `ui-ux-agent` | sonnet / medium | Design-system spec for `lib/design/` (Nu catalog) — presentational only, never reads a BLoC | `frontend-agent` flags a design decision is needed | No — spec doc only |
| `backend-agent` | opus / high | Implements Firebase/AdMob/FCM/BLE/service-layer code | `bff-agent`'s contract (if any) | Yes — `lib/services/`, Firestore/Firebase config |
| `qa-agent` | sonnet / medium | Runs tests after a feature lands, classifies failures | `frontend-agent` + `backend-agent` done, build gate clean | No — diagnose only |
| `flutter-compiler-agent` | haiku / low | Runs a real debug build, separates Dart errors from native ones | `bff-agent`, before QA | No — diagnose only |
| `android-compiler-agent` | sonnet / medium | Diagnoses Android native/Gradle failures, maintains the issue doc | `flutter-compiler-agent` flags Android | No — diagnose + document only |
| `ios-compiler-agent` | sonnet / medium | Diagnoses iOS native/Xcode/CocoaPods failures, maintains the issue doc | `flutter-compiler-agent` flags iOS | No — diagnose + document only |

Deliberately **not** in this tree, unlike the sibling projects it's modeled on:
- **No 3D-mesh agent** — NuCatch is a flat 2D game built entirely on the Nu widget catalog; there
  is no 3D asset pipeline in this codebase to back it.
- **No RevenueCat scope on `backend-agent`** — this app has no IAP/subscription package or
  entitlement code; `backend-agent` treats any purchase-related requirement as net-new
  infrastructure rather than an extension of existing code.

## Branch & release lifecycle (every change)

Spec: `.agents/rules/version-release-workflow.mdc` Step 0. One change in flight; branch from
`master`; ledger `.agents/work-queue.json` is written only by `deployer-agent`.

```mermaid
flowchart LR
    PLAN["project-manager<br/>plan: type, branch, ships"] --> OB["deployer-agent<br/>open-branch"]
    OB --> BUILD["feature-build pipeline<br/>(below) on the branch"]
    BUILD --> ASK{"user: merge?"}
    ASK -- "yes" --> MG["deployer-agent<br/>merge --no-ff into master"]
    MG -- "ships: none" --> DONE["done = merged"]
    MG -- "ships: backend/app" --> REL["deployer-agent<br/>release: patch+1, build+1, T=1,<br/>preflight"]
    REL --> CONF{"user: approve numbers,<br/>note, deploy?"}
    CONF -- "yes" --> DEP["backend deploy first →<br/>Android production →<br/>iOS production submit:true"]
    DEP --> CLOSE["deployer-agent close<br/>ledger done"]
```

## Feature-build pipeline

```mermaid
flowchart TD
    REQ[Requirement] --> OB0["deployer-agent<br/>open-branch"] --> PM1["project-manager<br/>(plan, grill user if unclear)"]
    PM1 -- "dispatch plan" --> BFF["bff-agent<br/>(contract)"]
    BFF -- contract.md --> FE["frontend-agent"]
    BFF -- contract.md --> BE["backend-agent"]
    FE -. "needs design decision?" .-> UIUX["ui-ux-agent"]
    UIUX -. "ui-spec.md" .-> FE
    FE --> BFF
    BE --> BFF
    BFF -- "build gate" --> FC["flutter-compiler-agent"]
    FC -- "Android native failure" --> AC["android-compiler-agent"]
    FC -- "iOS native failure" --> IC["ios-compiler-agent"]
    AC -- "fix needed" --> BFF
    IC -- "fix needed" --> BFF
    FC -- "Dart-level failure" --> BFF
    BFF -- "build OK" --> QA["qa-agent"]
    QA -- "contract mismatch / bug" --> BFF
    BFF -- "re-dispatch fix" --> FE
    BFF -- "re-dispatch fix" --> BE
    QA -- "pass" --> PM2["project-manager<br/>(ask user: merge?)"]
    PM2 --> MR0["deployer-agent<br/>merge → release"]

    classDef pm fill:#4363d8,color:#fff
    classDef bff fill:#f5c518,color:#000
    classDef ui fill:#bfef45,color:#000
    classDef fe fill:#3cb44b,color:#fff
    classDef be fill:#f58231,color:#000
    classDef qa fill:#42d4f4,color:#000
    classDef fc fill:#000075,color:#fff
    classDef ac fill:#808000,color:#fff
    classDef ic fill:#a9a9a9,color:#000
    class PM1,PM2 pm
    class BFF bff
    class UIUX ui
    class FE fe
    class BE be
    class QA qa
    class FC fc
    class AC ac
    class IC ic
```

Every arrow drawn from one specialist to another in the diagram above is a real `Agent`-tool
dispatch by that specialist, not just a report relayed by `project-manager` — see "The one rule"
above.

## Shared fix-retry budget

`bff-agent` tracks one 2-round automatic retry cap shared between build-gate failures and QA
failures (not two separate budgets). After 2 total rounds without a clean build-gate + QA pass,
`bff-agent` stops re-dispatching fixes itself and escalates the unresolved failure back to
`project-manager`, which either grills the user for direction or reports the unresolved failure
directly.

## QA's default vs. full-suite scope

`qa-agent` defaults to `flutter analyze` + the feature-relevant tests under `test/` and at most
one targeted `integration_test/*.dart` file — never the full multi-device suite, which is slow
and documented (`CLAUDE.md`) to have real disk-space/simulator constraints. `project-manager`
must explicitly ask for a full-suite run, which is reserved for pre-release requirements.
