FROM node:20

ARG TZ=Europe/Warsaw
ENV TZ="$TZ"

# Install core dev tools, Python, D-Bus/Keyring (for headless Google OAuth token storage),
# Xvfb/screenshot utilities, and fonts for headless browser rendering
RUN apt-get update && apt-get install -y --no-install-recommends \
  less \
  git \
  procps \
  sudo \
  fzf \
  zsh \
  man-db \
  unzip \
  gnupg2 \
  gh \
  jq \
  nano \
  vim \
  ca-certificates \
  curl \
  wget \
  ripgrep \
  fd-find \
  python3 \
  python3-pip \
  python3-venv \
  dbus-x11 \
  gnome-keyring \
  libsecret-1-0 \
  libsecret-tools \
  xdg-utils \
  xvfb \
  scrot \
  imagemagick \
  fonts-liberation \
  fonts-noto-color-emoji \
  && apt-get clean && rm -rf /var/lib/apt/lists/*

# Install Google Chrome (amd64) or Chromium (arm64) for screenshots & /browser automation
RUN ARCH=$(dpkg --print-architecture) && \
  if [ "$ARCH" = "amd64" ]; then \
    wget -q "https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb" -O /tmp/chrome.deb && \
    apt-get update && apt-get install -y --no-install-recommends /tmp/chrome.deb && \
    rm -f /tmp/chrome.deb && \
    apt-get clean && rm -rf /var/lib/apt/lists/*; \
  else \
    apt-get update && apt-get install -y --no-install-recommends chromium && \
    ln -sf /usr/bin/chromium /usr/local/bin/google-chrome && \
    apt-get clean && rm -rf /var/lib/apt/lists/*; \
  fi

# Install git-delta
ARG GIT_DELTA_VERSION=0.18.2
RUN ARCH=$(dpkg --print-architecture) && \
  wget -q "https://github.com/dandavison/delta/releases/download/${GIT_DELTA_VERSION}/git-delta_${GIT_DELTA_VERSION}_${ARCH}.deb" && \
  dpkg -i "git-delta_${GIT_DELTA_VERSION}_${ARCH}.deb" && \
  rm "git-delta_${GIT_DELTA_VERSION}_${ARCH}.deb"

ARG USERNAME=node

# Allow non-root node user passwordless sudo inside this isolated devcontainer
RUN echo "${USERNAME} ALL=(ALL) NOPASSWD:ALL" > "/etc/sudoers.d/${USERNAME}" && \
  chmod 0440 "/etc/sudoers.d/${USERNAME}"

# Ensure node user has access to npm-global, commandhistory, workspace, and Antigravity/keyring dirs
RUN mkdir -p /usr/local/share/npm-global \
  /commandhistory \
  /workspace \
  /home/node/.gemini/antigravity-cli \
  /home/node/.local/bin \
  /home/node/.local/share/keyrings \
  /home/node/.config/google-chrome \
  /home/node/host-downloads && \
  touch /commandhistory/.bash_history && \
  ln -sfn /home/node/host-downloads /home/node/Downloads && \
  chown -R node:node /usr/local/share /commandhistory /workspace /home/node

ENV DEVCONTAINER=true
ENV TERM=xterm-256color

WORKDIR /workspace

USER node

ENV NPM_CONFIG_PREFIX=/usr/local/share/npm-global
ENV PATH="/home/node/.local/bin:/usr/local/share/npm-global/bin:$PATH"
ENV SHELL=/bin/zsh
ENV EDITOR=nano
ENV VISUAL=nano

# Configure zsh with powerlevel10k, fzf, history persistence, and Antigravity helpers
ARG ZSH_IN_DOCKER_VERSION=1.2.0
RUN sh -c "$(wget -O- https://github.com/deluan/zsh-in-docker/releases/download/v${ZSH_IN_DOCKER_VERSION}/zsh-in-docker.sh)" -- \
  -p git \
  -p fzf \
  -a "source /usr/share/doc/fzf/examples/key-bindings.zsh" \
  -a "source /usr/share/doc/fzf/examples/completion.zsh" \
  -a "export PROMPT_COMMAND='history -a' && export HISTFILE=/commandhistory/.bash_history" \
  -a "if [ -r /usr/local/bin/agy-keyring-env.sh ]; then . /usr/local/bin/agy-keyring-env.sh; fi" \
  -a "alias agyd='agy --dangerously-skip-permissions'" \
  -a "alias agy-yolo='agy --dangerously-skip-permissions'" \
  -x

# Also configure zprofile and bashrc with keyring initialization and agy aliases
RUN printf '\n%s\n' \
  'if [ -r /usr/local/bin/agy-keyring-env.sh ]; then . /usr/local/bin/agy-keyring-env.sh; fi' \
  >> /home/node/.zprofile && \
  printf '\n%s\n' \
  'export PROMPT_COMMAND="history -a" && export HISTFILE=/commandhistory/.bash_history' \
  'if [ -r /usr/local/bin/agy-keyring-env.sh ]; then . /usr/local/bin/agy-keyring-env.sh; fi' \
  'alias agyd="agy --dangerously-skip-permissions"' \
  'alias agy-yolo="agy --dangerously-skip-permissions"' \
  >> /home/node/.bashrc

# Pre-install chrome-devtools-mcp for fast /browser subagent startup
RUN npm install -g chrome-devtools-mcp

# Install Antigravity CLI (agy) into /home/node/.local/bin so self-updates work without root
RUN curl -fsSL https://antigravity.google/cli/install.sh | bash && \
  test -x /home/node/.local/bin/agy

# Install helper scripts and normalize line endings (handles Windows CRLF checkouts)
COPY scripts/ /usr/local/bin/
USER root
RUN sed -i 's/\r$//' \
    /usr/local/bin/agy-keyring-env.sh \
    /usr/local/bin/agyd \
    /usr/local/bin/init-antigravity.sh \
    /usr/local/bin/init-host-downloads.sh \
    /usr/local/bin/start-chrome-debug \
    /usr/local/bin/screenshot && \
  chmod +x \
    /usr/local/bin/agy-keyring-env.sh \
    /usr/local/bin/agyd \
    /usr/local/bin/init-antigravity.sh \
    /usr/local/bin/init-host-downloads.sh \
    /usr/local/bin/start-chrome-debug \
    /usr/local/bin/screenshot
USER node
