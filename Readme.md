# Claude Code in Docker (Terminal-only)

Run Claude Code in an isolated Docker container from your terminal — no VS Code required.

## Prerequisites

- [Docker](https://docs.docker.com/get-docker/) installed and running
- An Anthropic account (Claude.ai subscription or API key)

## Files

```
claude-docker/
├── Dockerfile          # Container image definition
├── docker-compose.yml  # Optional: compose-based workflow
├── claude-docker.sh    # Convenience script to run from any project
└── README.md
```

## Setup

### Step 1 — Place these files somewhere permanent

```bash
mkdir -p ~/tools/claude-docker
# copy the files here
```

### Step 2 — Build the image (one-time)

```bash
cd ~/tools/claude-docker
docker build -t claude-code .
```

### Step 3 — Run Claude Code in your project

**Option A — Use the shell script (recommended)**

Copy `claude-docker.sh` to somewhere on your `$PATH`, or create an alias:

```bash
# In your ~/.zshrc or ~/.bashrc
alias claude-docker='~/tools/claude-docker/claude-docker.sh'
```

Then from any project directory:

```bash
cd ~/my-project
claude-docker
```

**Option B — Use docker run directly**

```bash
docker run --rm -it \
  -v "$(pwd):/workspace" \
  -v "claude-credentials:/home/claude/.claude" \
  -e CLAUDE_CONFIG_DIR=/home/claude/.claude \
  claude-code
```

**Option C — Use docker compose (from your project directory)**

Copy `docker-compose.yml` and `Dockerfile` into your project, then:

```bash
docker compose run --rm claude-code
```

## Authentication

On first run, Claude Code will prompt you to log in. Your credentials are stored
in a Docker volume called `claude-credentials` so you only authenticate once.

If you prefer to use an API key instead of OAuth:

```bash
docker run --rm -it \
  -v "$(pwd):/workspace" \
  -v "claude-credentials:/home/claude/.claude" \
  -e ANTHROPIC_API_KEY=your-key-here \
  claude-code
```

## Skip permission prompts (optional)

Because your code runs in an isolated container, it's safe to use:

```bash
claude-docker --dangerously-skip-permissions
```

This lets Claude execute commands without asking for confirmation each time.

## Updating Claude Code

When a new version of Claude Code is released, rebuild the image:

```bash
docker build --no-cache -t claude-code ~/tools/claude-docker
```