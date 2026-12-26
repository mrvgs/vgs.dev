output "zone_id" {
  description = "Cloudflare zone ID for mr-vgs.com."
  value       = cloudflare_zone.mr_vgs_com.id
}

output "worker_script_name" {
  description = "Deployed Worker script name."
  value       = cloudflare_workers_script.vgs.script_name
}

output "site_url" {
  description = "Custom-domain URL serving the Worker."
  value       = "https://${var.zone_name}"
}
