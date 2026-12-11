# Deskauto's Terraform state lives in the deskauto-network account (D21),
# reached through the role AWS Organizations created in every new account.
# The account already exists, so its ID is known at plan time.

locals {
  network_account_id = aws_organizations_account.deskauto["deskauto-network"].id
}

provider "aws" {
  alias  = "network"
  region = var.home_region

  assume_role {
    role_arn     = "arn:aws:iam::${local.network_account_id}:role/OrganizationAccountAccessRole"
    session_name = "terraform-deskauto-permanent"
  }

  allowed_account_ids = [local.network_account_id]

  default_tags {
    tags = {
      Project   = "deskgroup-network-foundation"
      Layer     = "permanent"
      Org       = "deskauto"
      ManagedBy = "terraform"
    }
  }
}

module "state_bucket" {
  source      = "../../modules/state-bucket"
  name_prefix = "deskauto"

  providers = {
    aws = aws.network
  }
}

output "state_bucket_name" {
  description = "Deskauto Terraform state bucket (in deskauto-network)."
  value       = module.state_bucket.bucket_name
}
