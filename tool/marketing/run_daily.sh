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
  echo "=== marketing-agent daily run: $(date) ==="
  claude -p "Run your full daily cycle now: (1) always raise and queue today's idea, (2) always check the approve stack and, if something's ready and nothing else is inProgress, dispatch the highest-priority approved idea end-to-end through project-manager, git-agent, and deployer-agent per your instructions. Follow .claude/agents/marketing-agent.md exactly, including the hard rules." \
    --agent marketing-agent \
    --dangerously-skip-permissions \
    --remote-control "marketing-agent-$(date +%Y-%m-%d)"
  echo "=== exit code: $? ==="
} >> "$LOG_FILE" 2>&1
