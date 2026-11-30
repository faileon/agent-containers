# open-code — OpenCode (2.x) on the user-agnostic agent-base.
FROM agent-base

# Installed system-wide as root (/usr/local); the runtime user cannot modify
# it, so `opencode upgrade` is a no-op by design -> rebuild the image instead.
# @opencode/cli's postinstall selects the native binary for this platform.
RUN npm install -g @opencode/cli @anthropic-ai/claude-code && \
    rm -rf /root/.npm && \
    echo "OpenCode: $(opencode --version)" && \
    echo "Claude Code: $(claude --version)" && \
    rm -rf /tmp/* /tmp/.[!.]*

ENV OPENCODE_DISABLE_AUTOUPDATE=true

CMD ["opencode"]
