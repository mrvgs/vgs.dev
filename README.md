# vgs.dev

Personal site built with a pinned external Quartz release and deployed to Cloudflare Workers with OpenTofu.

## Layout

- `content/` — notes and site content
- `quartz.config.yaml` — Quartz configuration
- `quartz.lock.json` — pinned plugin lockfile
- `scripts/quartz.sh` — fetches/caches Quartz outside this repo and runs it against this site
- `scripts/patches/` — local patches applied to the external Quartz checkout (`quartz-watch-gitignore.patch` fixes dev watch `EMFILE`)
- `infra/` — OpenTofu configuration for the Cloudflare zone, Worker, custom domain, and Workers.dev settings
- `.github/workflows/deploy.yml` — builds with `quartz-community/action@v1` and deploys with OpenTofu

Quartz framework/CLI source is **not committed** to this repository. It is fetched at the pinned `QUARTZ_VERSION` from `mise.toml` into:

```text
~/.cache/vgs.dev/quartz-<version>
```

Optional site overrides are supported at `quartz/static/` and `quartz/styles/custom.scss`; the helper script copies them into the external Quartz checkout before building.

## Local development

```bash
mise install
mise run install   # fetch Quartz 5.6.0 and install its dependencies outside the repo
mise run dev       # build + serve at http://localhost:8080
mise run build     # build into public/
```

To upgrade Quartz, change `QUARTZ_VERSION` in `mise.toml` and `quartz-version` in `.github/workflows/deploy.yml`, then run `mise run install`.

## Deploy

```bash
mise run build
cd infra
export CLOUDFLARE_API_TOKEN="..."
tofu init
tofu plan
tofu apply
```
