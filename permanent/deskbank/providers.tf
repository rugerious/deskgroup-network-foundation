# Runs in the Deskbank management account (a separate organisation).
# Credentials come from the shell (short-lived, from `aws login`).
# State is local for now and git-ignored; it moves to S3 in Task 3.
provider "aws" {
  region = var.home_region

  # Safety: refuse to run against any account but the Deskbank management
  # account, even if the shell holds credentials for another one.
  allowed_account_ids = [var.expected_account_id]

  default_tags {
    tags = {
      Project   = "deskgroup-network-foundation"
      Layer     = "permanent"
      Org       = "deskbank"
      ManagedBy = "terraform"
    }
  }
}
