output "deskbank_org_id" {
  description = "ID of the Deskbank organisation."
  value       = aws_organizations_organization.this.id
}

output "deskbank_workloads_ou_id" {
  description = "ID of the Deskbank workloads OU."
  value       = aws_organizations_organizational_unit.workloads.id
}

output "deskbank_account_ids" {
  description = "Deskbank member account IDs, by name. Keep these out of the repo."
  value       = { for k, a in aws_organizations_account.deskbank : k => a.id }
}
