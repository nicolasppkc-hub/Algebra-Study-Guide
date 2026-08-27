# Running n8n free on your own computer

n8n Cloud is the paid product. **Self-hosting the Community Edition is free** — you
run it on your own machine, there is no license key, no trial clock, and no limit on
workflows or executions. That is the route below.

One caveat worth knowing up front: n8n is *fair-code*, not strictly open source. The
Sustainable Use License lets you use it freely for internal and personal purposes; it
forbids reselling n8n itself as a hosted service. A handful of enterprise features
(SSO, log streaming, external secrets, multi-user projects beyond the free tier) stay
behind a paid license. Everything else — every node, every integration — is included.

## Option A — Docker (recommended)

Survives reboots, upgrades cleanly, and keeps n8n's dependencies out of your system.

1. Install [Docker Desktop](https://www.docker.com/products/docker-desktop/) and start it.
2. From this folder:

   ```bash
   bash setup.sh
   ```

   That generates a `.env` with a random encryption key and starts the container.
3. Open <http://localhost:5678> and create your owner account. It is stored locally —
   an email is asked for, but nothing is sent anywhere.

Day-to-day:

```bash
docker compose up -d        # start
docker compose stop         # stop (data is kept)
docker compose logs -f n8n  # watch logs
```

Upgrade to the latest release:

```bash
docker compose pull && docker compose up -d
```

### On Windows

`setup.sh` is a bash script, so use the PowerShell equivalent instead. Start Docker
Desktop first, then from this folder:

```powershell
powershell -ExecutionPolicy Bypass -File .\setup.ps1
```

The `-ExecutionPolicy Bypass` applies to that one invocation only — it does not change
any setting on your machine. Everything after this point (`docker compose up -d`,
`logs`, `pull`) is identical on Windows.

## Option B — Try it without installing anything

```bash
npx n8n
```

Downloads and runs n8n in one shot, on <http://localhost:5678>. Good for kicking the
tires. Data lands in `~/.n8n`, but nothing keeps it running after you close the
terminal, so it is not the setup you want long-term.

## Option C — Install with npm

Needs **Node.js 24 or newer** (n8n 2.x requires it). Check with `node --version`; if
you are behind, install via [nvm](https://github.com/nvm-sh/nvm) rather than
overwriting your system Node.

```bash
npm install -g n8n
n8n start
```

Same URL. To upgrade: `npm update -g n8n`. This route puts n8n's dependency tree
directly on your machine and is the most likely to break on a Node upgrade — prefer
Docker unless you have a reason not to.

## Backing up

Everything lives in the Docker volume `n8n_data` (or `~/.n8n` for options B and C):
workflows, credentials, and the SQLite database.

```bash
docker run --rm -v n8n_data:/data -v "$PWD:/backup" busybox \
  tar czf /backup/n8n-backup.tar.gz -C /data .
```

Back up `.env` alongside it. Credentials are encrypted with `N8N_ENCRYPTION_KEY`, and
without that exact key a restored backup cannot decrypt them.

## Troubleshooting

**Port 5678 already in use** — change the host side of the mapping in
`docker-compose.yml` to something like `"5679:5678"` and use that port in the URL.

**Cookie or "secure connection" error on load** — `N8N_SECURE_COOKIE=false` is already
set for plain-http localhost. If you moved n8n to another host, serve it over HTTPS and
remove that line instead.

**Webhooks need to be reachable from the internet** — a local install is not exposed by
default. For testing, tunnel it (`docker compose run --rm n8n start --tunnel`, or use
ngrok/Cloudflare Tunnel). For anything ongoing, put it behind a reverse proxy with TLS
and set `WEBHOOK_URL` to the public address.

**Timezone is wrong on scheduled workflows** — set `GENERIC_TIMEZONE` in `.env` to your
IANA zone, then `docker compose up -d` to apply it.

## Uninstalling

```bash
docker compose down -v   # -v also deletes the data volume, permanently
```
