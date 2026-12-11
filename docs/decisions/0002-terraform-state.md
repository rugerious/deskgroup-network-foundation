# ADR 0002: Terraform state in one bucket per organisation

- **Status:** Accepted
- **Date:** 2026-12-11
- **Task:** 3

## Context

Until now, both `permanent/` roots kept their state on a laptop. That state describes real, hard-to-remove resources: two organisations and three member accounts. A lost or corrupted file would mean importing everything back by hand.

Two constraints shaped where the state goes:

1. **Management accounts should carry as little as possible** (ADR 0001).
2. **Deskbank is a regulated bank.** It must not depend on Deskauto for anything, including where its infrastructure state lives.

## Options considered

### Deskauto
| Option | For | Against |
|---|---|---|
| **`deskauto-network` account** | Keeps the management account clean; proves cross-account access works | Terraform must assume a role to reach it |
| Management account | Simplest | Adds to the account that should carry nothing new |

### Deskbank
| Option | For | Against |
|---|---|---|
| **Management account** | The bank's state stays inside the bank | One more resource in the management account |
| `deskbank-credit` | Same pattern as Deskauto | Mixes tooling with a workload account |
| A new `deskbank-shared` tooling account | Cleanest; mirrors how banks separate tooling | One more account, hard to remove |

## Decision

**One state bucket per organisation, never shared:**
- Deskauto's bucket lives in **`deskauto-network`**, reached through `OrganizationAccountAccessRole`.
- Deskbank's bucket lives in **Deskbank's management account**.

Both use the same module: versioning, SSE-S3 encryption, all public access blocked, bucket-owner-enforced ownership, a TLS-only bucket policy, old versions expiring after 90 days, and `prevent_destroy`. Locking uses S3 native lock files (Terraform 1.10+), so no DynamoDB table.

## Consequences

- **Easier:** state survives the laptop; every change is versioned and recoverable; two people can't apply at once.
- **Harder:** Deskauto's backend must assume a role, configured in `backend.hcl`.
- **To watch:** bucket names contain account IDs, so `backend.hcl` is git-ignored and only a `.example` is committed.

## Cost

- **Hourly:** none.
- **Storage and requests:** pennies per month (state files are kilobytes).
- **Rejected option, for comparison:** a `deskbank-shared` account is free to create, but adds an account that takes 90 days to close.

## Evidence

- `terraform state list` works from both roots after `terraform init -migrate-state`.
- `aws s3api get-bucket-versioning`, `get-public-access-block` and `get-bucket-encryption` on both buckets.
- Region SCP and cross-account access proven in the same task: `deskauto-network` is reachable through the role, and `us-east-1` is denied by `DenyOutsideAllowedRegions`.
