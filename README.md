# guildhall-hermes

`nousresearch/hermes-agent` plus `vim`, `nano`, `less` and `jq`, baked into the image so they survive upgrades.

## Setup on the VPS

```bash
cp .env.example .env
```

Then:

```bash
docker compose build --pull
```

```bash
docker compose up -d
```

The compose file mirrors the stock one on the VPS (`/srv/hermes`, `/srv/hermes-stack/hermes.env`); the differences are the `build:` section, the image name and the container name (`guildhall-hermes`, previously `hermes-homelab`).

## Upgrading

Hermes: set `HERMES_VERSION` in `.env` to the new upstream tag (for example `v1.0.3`), then run the same two commands.

## Getting a shell in the container

```bash
docker exec -it -u hermes -w /opt/data guildhall-hermes bash -l
```

Run it as `hermes`, not root: files stay owned by the user the gateway runs as, and that user's home is `/opt/data`, the persistent volume. Your `~/.vimrc` / `~/.nanorc` therefore survive image upgrades.

## Adding tools

- apt packages: extend `EXTRA_APT_PACKAGES` in the `Dockerfile`.
- Image-wide vim defaults: `config/vimrc.local`.
- Claude Code CLI: its install is commented out in the `Dockerfile` (the agent uses API keys instead). To bake it back in, uncomment that block and pass `CLAUDE_CODE_VERSION` as a build arg in `docker-compose.yml`.
