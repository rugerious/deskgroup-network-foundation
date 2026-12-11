# Deskbank is a regulated subsidiary, so it gets its own organisation.
# Unlike Deskauto, this organisation is new, so Terraform owns it.
resource "aws_organizations_organization" "this" {
  feature_set          = "ALL"
  enabled_policy_types = ["SERVICE_CONTROL_POLICY"]

  # Trusted access for other services (RAM, Network Manager) is added in the
  # tasks that need it, with its own PR.
  aws_service_access_principals = []

  lifecycle {
    prevent_destroy = true
  }
}

locals {
  root_id = aws_organizations_organization.this.roots[0].id
}

resource "aws_organizations_organizational_unit" "workloads" {
  name      = "deskbank-workloads"
  parent_id = local.root_id
}

resource "aws_organizations_account" "deskbank" {
  for_each = var.deskbank_accounts

  name      = each.key
  email     = each.value
  parent_id = aws_organizations_organizational_unit.workloads.id

  # Removing this resource must never close a real account.
  close_on_deletion = false

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [role_name, iam_user_access_to_billing]
  }
}

resource "aws_iam_account_alias" "this" {
  account_alias = var.account_alias
}
