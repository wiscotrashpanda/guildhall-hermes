# guildhall-hermes

`nousresearch/hermes-agent` plus Claude Code, `vim`, `nano`, `less` and `jq`, baked into the image so they survive upgrades.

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

Claude Code only (with `CLAUDE_CODE_VERSION=latest`, Docker's layer cache would otherwise reuse the old install):

```bash
docker compose build --no-cache && docker compose up -d
```

## Using Claude Code in the container

```bash
docker exec -it -u hermes -w /opt/data guildhall-hermes bash -l
```

Run it as `hermes`, not root: files stay owned by the user the gateway runs as, and that user's home is `/opt/data`, the persistent volume. Claude Code's login and settings (`/opt/data/.claude/`, `/opt/data/.claude.json`) and your `~/.vimrc` / `~/.nanorc` therefore survive image upgrades. Log in once with `claude` and it sticks.

## Adding tools

- apt packages: extend `EXTRA_APT_PACKAGES` in the `Dockerfile`.
- Image-wide vim defaults: `config/vimrc.local`.
