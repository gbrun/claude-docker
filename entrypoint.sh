#!/usr/bin/env bash
# entrypoint.sh — Container entrypoint for Claude Code Docker.
#
# Startup order:
#   1. Source /workspace/.claude-startup.sh if it exists (set env vars, aliases, etc.)
#   2. If arguments were passed (docker run ... image <args>), execute them.
#   3. Otherwise, drop into an interactive zsh shell.

# If arguments were passed, run them (takes precedence over startup script)
if [ $# -gt 0 ]; then
  exec "$@"
fi

# Otherwise, source per-project startup script if present
if [ -f /workspace/.claude-startup.sh ]; then
  echo "Loading .claude-startup.sh ..."
  source /workspace/.claude-startup.sh
else
  exec zsh
fi
