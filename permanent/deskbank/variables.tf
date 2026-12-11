variable "expected_account_id" {
  description = "Deskbank management account ID. Terraform refuses to run anywhere else."
  type        = string
}

variable "home_region" {
  description = "Region the provider uses for regional API calls."
  type        = string
  default     = "eu-west-2"
}

variable "allowed_regions" {
  description = "Regions Deskbank workloads may use. Everything else is denied by SCP."
  type        = list(string)
  default     = ["eu-west-2", "eu-west-1"]
}

variable "account_alias" {
  description = "Friendly sign-in alias for the management account. Must be unique across AWS."
  type        = string
  default     = "deskbank-mgmt"
}

variable "deskbank_accounts" {
  description = "Member accounts to create in the Deskbank workloads OU. Key = account name, value = unique root email."
  type        = map(string)
}

variable "budget_limit_usd" {
  description = "Monthly budget for the whole Deskbank organisation, in USD."
  type        = number
  default     = 20
}

variable "budget_alert_email" {
  description = "Email that receives budget alerts."
  type        = string
}
