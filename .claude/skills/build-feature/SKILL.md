---
name: build-feature
description: Carry a NuCatch feature/bug requirement end-to-end through the project-manager agent tree — plan, contract, implementation, build-gate, and QA — without the user having to micromanage each step. Use when the user hands you a requirement, feature request, or bug report for this app and wants it fully delegated, not just explained.
---

# Build a NuCatch feature through the agent tree

This repo has a nine-agent chain-of-command under `.claude/agents/` (see
`.claude/agents/README.md` for the full roster and pipeline diagram). This skill is the front
door to it.

## What to do

1. Take the user's requirement text (the skill argument, or whatever they just asked for) and
   dispatch the `project-manager` agent with it, verbatim plus any context already established
   in this conversation (don't make `project-manager` re-derive facts you already know).
2. `project-manager` never writes code itself and may pause to ask the user clarifying questions
   (it will invoke the `grilling` skill itself when the requirement is genuinely ambiguous) —
   relay those questions to the user and feed the answers back into the same `project-manager`
   agent run, don't restart it.
3. Once `project-manager` reports a final verdict, relay it to the user as-is: what was
   implemented, what the build gate and QA verified, and any pending manual step (a signing
   issue, a Firebase/AdMob dashboard change, or a `../skeleton_core` change that still needs to
   be committed and pushed upstream). Don't summarize away the pending-manual-step list — that's
   often the most actionable part of the report.

## What not to do

- Don't bypass `project-manager` and dispatch `frontend-agent`/`backend-agent`/etc. yourself for
  anything beyond a trivial one-line edit — that's exactly the coordination this tree exists to
  handle.
- Don't commit or push on the user's behalf once `project-manager` reports done — that's always
  the user's explicit call.
