FROM ghcr.io/rubio-enterprises/base:main@sha256:fee717e6378b43d104a60d2cfc0e9fc19f8613164e4f433b674aa696acaa9c2d AS dev
ENV UV_PYTHON=3.15.3

USER root
# Mise 2026.11.1 reads the system config's lock at /etc/mise/mise.lock
# Native dependency sidecars under image/.mise/ are part of the lock
COPY image/ /etc/mise/
RUN --mount=type=secret,id=GITHUB_TOKEN /opt/standards/image/install.sh

FROM dev AS ci
COPY --link --from=ghcr.io/rubio-enterprises/runner:main@sha256:d48e1005e2befb53f575af7e483c9614d04afd5347007bdabf7ec9b90fe537ea --chown=1000:1000 /home/runner /opt/actions-runner
WORKDIR /opt/actions-runner

# Same home and cache paths as the eventual runner, not root's throwaway caches
COPY --chown=1000:1000 . /workspaces/warmup
RUN /opt/standards/image/warmup.sh
USER vscode
