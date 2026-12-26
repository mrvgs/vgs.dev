# OpenTofu representation of the existing Cloudflare deployment.
# The import blocks in imports.tf adopt these resources without recreating them.

resource "cloudflare_zone" "mr_vgs_com" {
  account = {
    id = var.cloudflare_account_id
  }

  name   = var.zone_name
  type   = "full"
  paused = false
}

resource "cloudflare_workers_script" "vgs" {
  account_id          = var.cloudflare_account_id
  script_name         = var.worker_name
  compatibility_date  = "2026-06-15"
  compatibility_flags = ["nodejs_compat"]
  usage_model         = "standard"
  logpush             = false

  # Static Quartz build output deployed as Workers Assets.
  assets = {
    directory = "${path.module}/../public"

    config = {
      base_path          = "/"
      html_handling      = "auto-trailing-slash"
      not_found_handling = "none"
      run_worker_first   = false
    }
  }

  observability = {
    enabled             = true
    head_sampling_rate  = 1
    redact_query_string = false

    logs = {
      enabled            = true
      invocation_logs    = true
      head_sampling_rate = 1
      persist            = true
    }

    traces = {
      enabled            = false
      head_sampling_rate = 1
      persist            = true
    }
  }
}

resource "cloudflare_workers_script_subdomain" "vgs" {
  account_id       = var.cloudflare_account_id
  script_name      = cloudflare_workers_script.vgs.script_name
  enabled          = true
  previews_enabled = true
}

resource "cloudflare_workers_custom_domain" "vgs" {
  account_id       = var.cloudflare_account_id
  zone_id          = cloudflare_zone.mr_vgs_com.id
  hostname         = var.zone_name
  service          = cloudflare_workers_script.vgs.script_name
  environment      = "production"
  enabled          = true
  previews_enabled = false
}
