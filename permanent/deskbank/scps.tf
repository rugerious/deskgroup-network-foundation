# Same guardrails as the Deskauto OU, written for a new organisation.
# (Both orgs carry their own copy on purpose: they are separate companies.)

resource "aws_organizations_policy" "deny_leave_and_close" {
  name        = "DenyLeaveAndCloseAccount"
  description = "Member accounts can't leave the organisation or close themselves."
  type        = "SERVICE_CONTROL_POLICY"

  # Policies need the organisation to exist first. Nothing in the policy
  # references the org, so Terraform must be told (breakage note 03).
  depends_on = [aws_organizations_organization.this]

  content = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid    = "DenyLeaveAndClose"
      Effect = "Deny"
      Action = [
        "organizations:LeaveOrganization",
        "account:CloseAccount",
      ]
      Resource = "*"
    }]
  })
}

resource "aws_organizations_policy" "deny_outside_regions" {
  name        = "DenyOutsideAllowedRegions"
  description = "Deny actions outside ${join(", ", var.allowed_regions)}, except global services."
  type        = "SERVICE_CONTROL_POLICY"

  # Policies need the organisation to exist first. Nothing in the policy
  # references the org, so Terraform must be told (breakage note 03).
  depends_on = [aws_organizations_organization.this]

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

resource "aws_organizations_policy_attachment" "deny_leave_and_close" {
  policy_id = aws_organizations_policy.deny_leave_and_close.id
  target_id = aws_organizations_organizational_unit.workloads.id
}

resource "aws_organizations_policy_attachment" "deny_outside_regions" {
  policy_id = aws_organizations_policy.deny_outside_regions.id
  target_id = aws_organizations_organizational_unit.workloads.id
}
