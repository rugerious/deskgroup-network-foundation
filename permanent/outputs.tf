output "deskauto_ou_id" {
  description = "ID of the Deskauto OU."
  value       = aws_organizations_organizational_unit.deskauto.id
}

output "deskauto_account_ids" {
  description = "Deskauto member account IDs, by name. Keep these out of the repo."
  value       = { for k, a in aws_organizations_account.deskauto : k => a.id }
}
