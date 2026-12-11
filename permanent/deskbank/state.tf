# Deskbank's Terraform state lives in its own management account (D21):
# the bank's state never leaves the bank's organisation.

module "state_bucket" {
  source      = "../../modules/state-bucket"
  name_prefix = "deskbank"
}

output "state_bucket_name" {
  description = "Deskbank Terraform state bucket (in the Deskbank management account)."
  value       = module.state_bucket.bucket_name
}
