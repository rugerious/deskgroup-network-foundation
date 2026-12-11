# Runs in the existing organisation's management account (Deskauto org).
# State is local for now and git-ignored; it moves to S3 in Task 3.
provider "aws" {
  region = var.home_region

  default_tags {
    tags = {
      Project   = "deskgroup-network-foundation"
      Layer     = "permanent"
      ManagedBy = "terraform"
    }
  }
}
