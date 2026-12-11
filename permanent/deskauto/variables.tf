variable "expected_account_id" {
  description = "Deskauto management account ID. Terraform refuses to run anywhere else."
  type        = string
}

variable "home_region" {
  description = "Region the provider uses for regional API calls."
  type        = string
  default     = "eu-west-2"
}

variable "allowed_regions" {
  description = "Regions workloads in the Deskauto OU may use. Everything else is denied by SCP."
  type        = list(string)
  default     = ["eu-west-2", "eu-west-1"]
}

variable "deskauto_accounts" {
  description = "Member accounts to create in the Deskauto OU. Key = account name, value = unique root email."
  type        = map(string)
}

variable "budget_limit_usd" {
  description = "Monthly budget for all Deskauto accounts combined, in USD."
  type        = number
  default     = 20
}

variable "budget_alert_email" {
  description = "Email that receives budget alerts."
  type        = string
}
