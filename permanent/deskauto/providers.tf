# Runs in the existing organisation's management account (Deskauto org).
# State is local for now and git-ignored; it moves to S3 in Task 3.
provider "aws" {
  region = var.home_region

  # Safety: refuse to run against any account but the Deskauto management
  # account, even if the shell holds credentials for another one.
  allowed_account_ids = [var.expected_account_id]

  default_tags {
    tags = {
      Project   = "deskgroup-network-foundation"
      Layer     = "permanent"
      Org       = "deskauto"
      ManagedBy = "terraform"
    }
  }
}
