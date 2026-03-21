FROM node:20-alpine

# Install git and other useful tools
RUN apk add --no-cache git curl bash zsh

# Install Claude Code globally
RUN npm install -g @anthropic-ai/claude-code

# Create a non-root user
RUN addgroup -S claude && adduser -S claude -G claude

# Create the config dir and give ownership to claude user
RUN mkdir -p /home/claude/.claude && chown -R claude:claude /home/claude

# Set working directory (will be mounted from host)
WORKDIR /workspace

# Switch to non-root user
USER claude

CMD ["claude"]