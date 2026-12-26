# Adopt the already-deployed Cloudflare resources into OpenTofu state.
# These blocks are idempotent once the resources are in state.

import {
  to = cloudflare_zone.mr_vgs_com
  id = var.zone_id
}

import {
  to = cloudflare_workers_script.vgs
  id = "${var.cloudflare_account_id}/${var.worker_name}"
}

import {
  to = cloudflare_workers_script_subdomain.vgs
  id = "${var.cloudflare_account_id}/${var.worker_name}"
}

import {
  to = cloudflare_workers_custom_domain.vgs
  id = "${var.cloudflare_account_id}/${var.workers_custom_domain_id}"
}
