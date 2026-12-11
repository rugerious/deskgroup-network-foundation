# --- Reuse the SCP that already exists in this organisation ---------------

data "aws_organizations_policies" "scp" {
  filter = "SERVICE_CONTROL_POLICY"
}

data "aws_organizations_policy" "scp" {
  for_each  = toset(data.aws_organizations_policies.scp.ids)
  policy_id = each.value
}

locals {
  scp_ids_by_name = { for id, p in data.aws_organizations_policy.scp : p.name => id }
}

resource "aws_organizations_policy_attachment" "deny_leave_and_close" {
  policy_id = local.scp_ids_by_name["DenyLeaveAndCloseAccount"]
  target_id = aws_organizations_organizational_unit.deskauto.id
}

# --- New SCP: deny everything outside the allowed regions -----------------
# Global services are exempt. networkmanager is critical: Cloud WAN's global
# control plane is homed outside our regions, so denying it would break Task 4.

resource "aws_organizations_policy" "deny_outside_regions" {
  name        = "DenyOutsideAllowedRegions"
  description = "Deny actions outside ${join(", ", var.allowed_regions)}, except global services."
  type        = "SERVICE_CONTROL_POLICY"

  content = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid    = "DenyOutsideAllowedRegions"
      Effect = "Deny"
      NotAction = [
        "account:*",
        "acm:*",
        "budgets:*",
        "ce:*",
        "cloudfront:*",
        "cur:*",
        "directconnect:*",
        "ec2:DescribeRegions",
        "ec2:DescribeTransitGateways",
        "ec2:DescribeVpnGateways",
        "globalaccelerator:*",
        "health:*",
        "iam:*",
        "kms:*",
        "networkmanager:*",
        "organizations:*",
        "pricing:*",
        "route53:*",
        "route53domains:*",
        "s3:GetAccountPublic*",
        "s3:ListAllMyBuckets",
        "s3:PutAccountPublic*",
        "shield:*",
        "sts:*",
        "support:*",
        "trustedadvisor:*",
        "waf:*",
        "wafv2:*",
      ]
      Resource = "*"
      Condition = {
        StringNotEquals = {
          "aws:RequestedRegion" = var.allowed_regions
        }
      }
    }]
  })
}

resource "aws_organizations_policy_attachment" "deny_outside_regions" {
  policy_id = aws_organizations_policy.deny_outside_regions.id
  target_id = aws_organizations_organizational_unit.deskauto.id
}
