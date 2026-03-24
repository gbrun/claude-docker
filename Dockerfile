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

# Install Oh My Zsh using the unattended installation script
# The "|| true" at the end prevents the build from failing if the script returns a non-zero exit code
RUN sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended || true
RUN curl -fsSL https://bun.sh/install | bash || true

# Copy entrypoint script
COPY --chown=claude:claude entrypoint.sh /usr/local/bin/entrypoint.sh

ENTRYPOINT ["entrypoint.sh"]
CMD []