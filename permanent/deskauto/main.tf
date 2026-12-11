# The organisation already exists, so we read it instead of managing it.
# Managing it would mean importing it, and one wrong plan could change
# org-wide settings that existing projects depend on.
data "aws_organizations_organization" "this" {}

locals {
  root_id = data.aws_organizations_organization.this.roots[0].id
}

# Everything Deskauto lives in its own OU, so its guardrails never touch
# the accounts that already exist in this organisation.
resource "aws_organizations_organizational_unit" "deskauto" {
  name      = "deskauto"
  parent_id = local.root_id
}

resource "aws_organizations_account" "deskauto" {
  for_each = var.deskauto_accounts

  name      = each.key
  email     = each.value
  parent_id = aws_organizations_organizational_unit.deskauto.id

  # Removing this resource must never close a real account.
  close_on_deletion = false

  lifecycle {
    prevent_destroy = true
    # AWS doesn't return these after creation, so Terraform would show a
    # change on every plan without this.
    # tags / tags_all: TagResource on these accounts fails with
    # ConcurrentModificationException (breakage note 02).
    ignore_changes = [role_name, iam_user_access_to_billing, tags, tags_all]
  }
}
