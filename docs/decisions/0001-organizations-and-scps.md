# ADR 0001: Organizations, an OU and SCPs instead of Control Tower

- **Status:** Accepted
- **Date:** 2026-12-11
- **Task:** 2

## Context

Deskauto needs a multi-account foundation: separate accounts for the network and for the dealerships, with guardrails that stop mistakes before they cost money or break regulation.

Two facts shaped the decision:

1. **An organisation already exists.** It has SCPs enabled, a `DenyLeaveAndCloseAccount` policy, two empty member accounts, and a management account that already runs older workloads.
2. **Cost matters.** This is built and destroyed session by session. Anything that bills continuously has to justify itself.

## Options considered

### Option A: AWS Control Tower landing zone
- How it works: AWS sets up a landing zone with log archive and audit accounts, guardrails and Account Factory.
- Pros: opinionated best practice, detective and preventive controls out of the box.
- Cons: enables services that bill continuously (AWS Config, organisation CloudTrail), takes time to deploy, and is hard to remove cleanly. It also wants to own the organisation's structure, which conflicts with the existing accounts.

### Option B: A brand-new organisation for Deskauto
- How it works: a new management account, a new org, everything clean.
- Pros: a management account with no workloads.
- Cons: one more root account to secure and one more card, to avoid a problem we can contain.

### Option C: A dedicated OU in the existing organisation, with SCPs in Terraform
- How it works: a `deskauto` OU holds new member accounts created by Terraform. SCPs attach to the OU only.
- Pros: no continuous cost, nothing outside Terraform, existing accounts untouched, reuses the existing `DenyLeaveAndCloseAccount` SCP.
- Cons: the management account still carries legacy workloads.

## Decision

We chose **Option C**. It gives the same preventive guardrails Control Tower would apply to this OU, at no running cost, without touching the accounts that already exist.

## Consequences

- **Easier:** every guardrail is code, reviewed in a PR. New accounts cost nothing until something runs in them.
- **Harder:** no detective controls (AWS Config rules) yet. We rely on preventive SCPs and budgets.
- **To watch:**
  - SCPs never apply to the management account. Nothing for Deskauto is ever deployed there.
  - The management account still runs older workloads. Moving them to member accounts is tracked as a separate task.
  - Terraform runs as an IAM user with long-lived keys. Moving to IAM Identity Center is tracked as a separate task.

## Guardrails on the `deskauto` OU

| SCP | Effect |
|---|---|
| `DenyLeaveAndCloseAccount` (existing) | Accounts can't leave the org or close themselves |
| `DenyOutsideAllowedRegions` (new) | Only `eu-west-2` and `eu-west-1`, with global services exempt. `networkmanager:*` is exempt on purpose: Cloud WAN's global control plane would break otherwise |

## Deskbank: a second, separate organisation

Deskbank is a regulated subsidiary, so it gets its **own** organisation rather than an OU inside Deskauto's. That separation is the whole point of the cross-organisation design in later tasks (RAM sharing, Transit Gateway peering).

- **New management account,** created by hand (an account can't create itself), root MFA on, no root access keys.
- **Day-to-day access** through an IAM user with console sign-in and MFA. The CLI uses `aws login`, so there are **no long-lived access keys** in this organisation.
- **Terraform owns the organisation** (`aws_organizations_organization`), because it's new. Deskauto's organisation is only read, because it already existed.
- **Same guardrails, own copy:** `DenyLeaveAndCloseAccount` and `DenyOutsideAllowedRegions` on the `deskbank-workloads` OU.
- **Budget:** $20 per month for the whole organisation (no account filter needed, everything in it is Deskbank).

## Safety: each Terraform root is locked to its account

Both roots set `allowed_account_ids`. With two organisations and credentials that can switch in the same shell, a plan against the wrong account is a real risk. Terraform now refuses to run unless the credentials belong to the expected management account.

## Cost

- **Hourly:** zero. Organizations, OUs, SCPs and member accounts are free.
- **Data transfer:** none at this layer.
- **Rejected option, for comparison:** Control Tower is free itself, but the AWS Config recording and organisation trail it enables bill continuously in every governed account and region.

## Evidence

- `terraform plan` / `apply` output for `permanent/`
- `aws organizations list-accounts-for-parent --parent-id <deskauto-ou>` shows both accounts
- `aws organizations list-policies-for-target --target-id <deskauto-ou> --filter SERVICE_CONTROL_POLICY` shows both SCPs
