#!/usr/bin/env bash
# claude-docker.sh
# Run Claude Code in Docker from any project directory.
# Usage: claude-docker.sh [project-path] [claude args]


PROJECT=${1:-$(pwd)}  # defaults to current dir if no arg given

DIR_HASH=$(echo -n "$PROJECT" | md5sum | cut -c1-8)
IMAGE_NAME="claude-code-${DIR_HASH}"
CREDENTIALS_VOLUME="claude-credentials"

# Build the image if it doesn't exist yet
if ! docker image inspect "$IMAGE_NAME" &>/dev/null; then
  echo "Building Claude Code Docker image..."
  SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  docker build -t "$IMAGE_NAME" "$SCRIPT_DIR"
fi

# Remaining args after the project path are passed as the container command
shift 2>/dev/null || true

# Run Claude Code, mounting the current directory as the workspace
docker run --rm -it \
  --name "claude-code-session-${DIR_HASH}" \
  -v "$PROJECT:/workspace" \
  -v "$CREDENTIALS_VOLUME:/home/claude/.claude" \
  -e CLAUDE_CONFIG_DIR=/home/claude/.claude \
  "$IMAGE_NAME" "$@"