#!/bin/bash
# Headless daily driver for marketing-agent. Invoked by launchd at 5am local time —
# see docs/marketing-ideas/README.md "Automation" for pause/resume/manual-run commands.
set -uo pipefail

REPO_DIR="/Volumes/DATA/BOM_DATA/flutter_projects/nucatch-with-bloc"
LOG_DIR="$REPO_DIR/docs/marketing-ideas/logs"
mkdir -p "$LOG_DIR"
LOG_FILE="$LOG_DIR/$(date +%Y-%m-%d_%H%M%S).log"

cd "$REPO_DIR" || exit 1

{
  echo "=== project-manager daily marketing run: $(date) ==="
  claude -p "MARKETING-PIPELINE REQUEST (daily-cycle). Delegate this straight to marketing-agent per your workflow's marketing-pipeline short-circuit — do not clarify/grill, do not run your normal 8-step requirement workflow at this level. Tell marketing-agent: run your full daily cycle now: (1) always raise and queue today's idea, (2) always check the approve stack and, if something's ready and nothing else is inProgress, dispatch the highest-priority approved idea end-to-end through project-manager (a fresh nested call), git-agent, and deployer-agent per your instructions. Follow .claude/agents/marketing-agent.md exactly, including the hard rules. Relay marketing-agent's final report back verbatim." \
    --agent project-manager \
    --dangerously-skip-permissions \
    --remote-control "marketing-agent-$(date +%Y-%m-%d)"
  echo "=== exit code: $? ==="
} >> "$LOG_FILE" 2>&1
