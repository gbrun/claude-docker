# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What This Repo Is

A minimal Docker setup for running Claude Code in an isolated container from any terminal — no VS Code required. Three files do all the work: `Dockerfile`, `docker-compose.yml`, and `claude-docker.sh`.

## Common Commands

**Build the image (one-time or after changes):**
```bash
docker build -t claude-code .
```

**Rebuild to pick up a new Claude Code release:**
```bash
docker build --no-cache -t claude-code .
```

**Run via the shell script (mounts current directory as workspace):**
```bash
./claude-docker.sh              # uses $(pwd) as project path
./claude-docker.sh /path/to/project
```

**Run via docker compose (when Dockerfile is co-located with the project):**
```bash
docker compose run --rm claude-code
```

**Run directly with docker (with credentials volume):**
```bash
docker run --rm -it \
  -v "$(pwd):/workspace" \
  -v "claude-credentials:/home/claude/.claude" \
  -e CLAUDE_CONFIG_DIR=/home/claude/.claude \
  claude-code
```

## Architecture

- **`Dockerfile`** — `node:20-alpine` base; installs git, curl, bash, and `@anthropic-ai/claude-code` globally; creates a non-root user `claude`; sets `/workspace` as the working directory. The default `CMD` is `claude`.
- **`claude-docker.sh`** — Auto-builds the image if missing, then mounts the project directory (first arg or `$(pwd)`) as `/workspace` with the `claude-credentials` volume, and drops into `/bin/sh`. Run `claude` (or `claude --dangerously-skip-permissions`) from that shell.
- **`docker-compose.yml`** — Alternative launcher; mounts `.` as `/workspace` and the named volume `claude-credentials` for persistent auth.

## Key Design Decisions

- **Credentials volume** — A named Docker volume (`claude-credentials`) mounted at `/home/claude/.claude` persists OAuth login across sessions. `CLAUDE_CONFIG_DIR=/home/claude/.claude` must be set so Claude Code finds it. Both `claude-docker.sh` and `docker-compose.yml` wire this up.
- **Non-root user** — The container runs as `claude` (UID/GID from Alpine's `adduser -S`) for security.
- **`--dangerously-skip-permissions` is safe here** — Because code runs inside an isolated container, skipping per-command permission prompts is a reasonable workflow choice. When using `claude-docker.sh` (which drops to `/bin/sh`), pass the flag after entering the shell: `claude --dangerously-skip-permissions`. When running via `docker run` or `docker compose`, pass it as the `claude` command argument.
- **API key auth** — Pass `-e ANTHROPIC_API_KEY=your-key` to `docker run` as an alternative to OAuth.
