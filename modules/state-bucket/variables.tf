variable "name_prefix" {
  description = "Prefix for the bucket name, e.g. the organisation (deskauto, deskbank)."
  type        = string
}

variable "noncurrent_version_days" {
  description = "Days to keep old state versions before they expire."
  type        = number
  default     = 90
}
