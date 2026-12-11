# Custom Hermes Agent image: upstream + editors.
#
# Only adds layers on top of the upstream image. ENTRYPOINT, CMD, the s6
# supervision tree and the /opt/data volume are inherited untouched, so it is
# a drop-in replacement for nousresearch/hermes-agent in docker-compose.yml.

ARG HERMES_VERSION=latest
FROM nousresearch/hermes-agent:${HERMES_VERSION}

# Upstream already ends as root (s6 drops to the hermes user per service);
# stated explicitly so these layers don't depend on that staying true.
USER root

# Extra apt packages. Add more here or with --build-arg EXTRA_APT_PACKAGES="...".
ARG EXTRA_APT_PACKAGES="vim nano less jq"
RUN apt-get -o Acquire::Retries=3 update && \
    DEBIAN_FRONTEND=noninteractive apt-get -o Acquire::Retries=3 install -y --no-install-recommends \
        ${EXTRA_APT_PACKAGES} && \
    rm -rf /var/lib/apt/lists/*

# Claude Code install: disabled, the agent uses API keys instead.
# Uncomment this block to bake the Claude Code CLI back into the image, and
# pass CLAUDE_CODE_VERSION as a build arg in docker-compose.yml to pin it.
#
# # Claude Code, installed system-wide into /usr/local (root-owned, on PATH for
# # every user). Upstream ships node/npm as /usr/local/bin symlinks into its own
# # toolchain store, so --prefix keeps the install out of that store.
# # Pin with --build-arg CLAUDE_CODE_VERSION=x.y.z for reproducible builds.
# # The image's npm blocks install scripts by default; Claude Code's postinstall
# # is what fetches the native binary, so it is allowed explicitly (and only it).
# ARG CLAUDE_CODE_VERSION=latest
# RUN npm install -g --prefix /usr/local --no-audit --no-fund \
#         --allow-scripts=@anthropic-ai/claude-code \
#         "@anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}" && \
#     npm cache clean --force && \
#     claude --version
#
# # The install is root-owned and the root filesystem resets on every container
# # recreate, so self-updates can't stick: update by rebuilding the image instead.
# ENV DISABLE_AUTOUPDATER=1

ENV EDITOR=vim

# Image-wide vim defaults (per-user ~/.vimrc in /opt/data still wins).
COPY --chmod=0644 config/vimrc.local /etc/vim/vimrc.local
