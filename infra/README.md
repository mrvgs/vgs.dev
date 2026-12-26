# Cloudflare OpenTofu configuration

This configuration traces the existing Cloudflare deployment for `mr-vgs.com` back to OpenTofu.

## Existing resources discovered

| Resource | Identifier |
| --- | --- |
| Cloudflare account | `90e6dabab0a9bb0c058c89be8136d2d4` |
| Zone `mr-vgs.com` | `80a8a60c241bddec7a749f6cdf9c0f67` |
| Worker `vgs` | `3104636fac854bf99a222b5adec7f3bd` |
| Worker version currently deployed | `13b3f8af-a50c-46cd-9aae-dbe049680b71` (assets-only, compatibility date `2026-06-15`, `nodejs_compat`) |
| Workers custom domain | `46d62eb675a384ca40f98e756801da1de527ea9f` (`mr-vgs.com` -> `vgs`) |
| Workers.dev subdomain | `samvardhan777` (`https://vgs.samvardhan777.workers.dev`, previews enabled) |
| Zone plan | Free Website |

The Worker serves the Quartz static build from `../public` using Workers Assets:
`html_handling = "auto-trailing-slash"`, `not_found_handling = "none"`,
`run_worker_first = false`, `base_path = "/"`.

## Adopt the existing resources

Build the site first so `../public` exists:

```bash
mise run build
```

Then import and compare:

```bash
cd infra
tofu init
export CLOUDFLARE_API_TOKEN="..." # needs Workers Scripts Edit, Workers Routes/Workers Admin, Zone Read/Edit
tofu plan
```

Review the plan before applying. The import blocks attach the existing zone, Worker,
Workers.dev toggle, and custom domain to state instead of creating replacements:

```bash
tofu apply
```

## Notes

- `cloudflare_workers_custom_domain` manages the `mr-vgs.com` routing to the `vgs` Worker.
  Cloudflare manages the custom-domain DNS attachment as part of that resource, so no
  duplicate DNS record is declared here.
- The API token used by the MCP Cloudflare integration could read the Worker and zone but
  lacked `dns.read`, so additional zone DNS records could not be inspected or imported.
- The account-level `workers.dev` subdomain `samvardhan777` is an account setting; the
  provider exposes the per-Worker toggle (`cloudflare_workers_script_subdomain`) modeled here.
