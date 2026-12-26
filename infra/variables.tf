variable "cloudflare_account_id" {
  description = "Cloudflare account that owns the worker and zone."
  type        = string
  default     = "90e6dabab0a9bb0c058c89be8136d2d4"
}

variable "zone_id" {
  description = "Existing Cloudflare zone ID for mr-vgs.com."
  type        = string
  default     = "80a8a60c241bddec7a749f6cdf9c0f67"
}

variable "zone_name" {
  description = "Apex hostname attached to the worker."
  type        = string
  default     = "mr-vgs.com"
}

variable "worker_name" {
  description = "Existing Worker script name."
  type        = string
  default     = "vgs"
}

variable "workers_custom_domain_id" {
  description = "Existing Workers custom-domain ID (used by the import block)."
  type        = string
  default     = "46d62eb675a384ca40f98e756801da1de527ea9f"
}
