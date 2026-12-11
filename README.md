# Deskgroup Network Foundation

A car gets sold in Wigan. Within seconds, the request for credit crosses two companies, two AWS organisations, a firewall and a BGP session, and comes back approved. Almost nobody sees the network that makes that possible. This repository is that network.

> **Disclaimer:** Deskauto and Deskbank are fictional companies created for this project. They have no connection to any real organisation.

---

## The problem

**Deskauto** is a UK car retail group with dealerships across the country.
**Deskbank** is its captive finance bank: it approves the credit behind every car Deskauto sells.

The bank is regulated, so it lives in its own AWS organisation. The two companies built their networks independently, so some IP ranges overlap. Every credit application has to:

1. leave a dealership,
2. cross into the bank's organisation,
3. pass inspection on the way in,
4. get approved,
5. and come back.

Deskauto's dealer management system also runs in Azure, and some dealerships still sit behind on-premises routers.

This repository designs, builds and documents the network that connects all of it.

## What it covers

| Area | AWS / tooling |
|---|---|
| Global core network | AWS Cloud WAN: core network policy, segments, sharing, attachment policies |
| Multi-account foundations | AWS Organizations, SCPs (two organisations) |
| Cross-organisation connectivity | AWS RAM sharing of the core network, Transit Gateway peering |
| IP addressing | AWS IPAM, overlapping ranges, private NAT vs Cloud WAN 1:1 NAT |
| Inspection | AWS Network Firewall via service insertion |
| Hybrid connectivity | Site-to-Site VPN, BGP (FRR), ASN planning, route filtering and summarisation |
| Multi-cloud | AWS ↔ Azure VPN with BGP |
| Hybrid DNS | Route 53 Resolver endpoints, shared forwarding rules, private hosted zones |
| Private access and egress | Centralised VPC endpoints, central egress, Route 53 DNS Firewall |
| Observability | VPC Flow Logs, Reachability Analyzer |
| Automation | Terraform, Python (boto3), Ansible |

## Architecture

_Diagram arrives with the first core network (Task 4)._

## Repository layout

```text
.
├── modules/          # reusable modules (state-bucket)
├── permanent/
│   ├── deskauto/     # Deskauto OU, accounts, SCPs, budget — long-lived
│   └── deskbank/     # Deskbank organisation, accounts, SCPs, budget — long-lived
├── base/             # the healthy network — built and destroyed every session
├── scenarios/        # each scenario breaks one thing on top of base
├── verify/           # scripts that prove the network works (or doesn't)
├── docs/
│   ├── decisions/    # architecture decision records (ADRs)
│   └── diagrams/
└── .github/workflows # CI: fmt, validate, tflint, checkov
```

**Two layers, on purpose.** Accounts and organisations are slow to create and slow to close, so they live in `permanent/`. Everything that bills by the hour (Cloud WAN, firewalls, Transit Gateways) lives in `base/` and is destroyed at the end of every working session.

## Architecture decisions

Every trade-off is written down: context, options, decision, consequences, and cost.

| ADR | Decision | Status |
|---|---|---|
| [0000](docs/decisions/0000-template.md) | ADR template | Template |
| [0001](docs/decisions/0001-organizations-and-scps.md) | Organizations, an OU and SCPs instead of Control Tower | Accepted |
| [0002](docs/decisions/0002-terraform-state.md) | Terraform state in one bucket per organisation | Accepted |
| — | Segment matrix | Planned (Task 4) |
| — | Addressing strategy (IPAM) | Planned (Task 5) |
| — | Inspection model and cost | Planned (Task 6) |
| — | Private NAT vs Cloud WAN 1:1 NAT for overlapping ranges | Planned (Task 7) |
| — | Direct attachment vs Transit Gateway peering for a regulated subsidiary | Planned (Task 8) |
| — | ASN plan, route filtering and summarisation | Planned (Task 9) |
| — | Multi-cloud connection pattern (AWS ↔ Azure) | Planned (Task 10) |
| — | Hybrid DNS design | Planned (Task 14) |
| — | Endpoints and egress model | Planned (Task 15) |

ADRs are numbered in the order they're written.

## Roadmap

| # | Milestone | Status |
|---|---|---|
| 1 | Repository and CI | ✅ Done |
| 2 | Two organisations with guardrails | ✅ Done |
| 3 | Terraform reaches every account | 🟦 In progress |
| 4 | First core network and segment matrix | ⬜ |
| 5 | IPAM hands out the addresses | ⬜ |
| 6 | Centralised inspection | ⬜ |
| 7 | Cross-organisation, step 1: RAM share and overlapping ranges | ⬜ |
| 8 | Cross-organisation, step 2: the bank's own Transit Gateway | ⬜ |
| 9 | On-premises with BGP | ⬜ |
| 10 | Azure connection | ⬜ |
| 14 | Hybrid DNS | ⬜ |
| 15 | Private service access and central egress | ⬜ |
| 16 | Credit application flow, end to end | ⬜ |
| 17 | High-level and low-level design documents | ⬜ |
| 11 | Phase 1 gate report | ⬜ |

## Cost discipline

This network costs roughly $2–3 an hour when fully built. Forgotten for a month, it costs more than $1,500. So:

- every billable resource is in Terraform, nothing is clicked in the console,
- the `base/` layer is destroyed at the end of every session,
- each organisation has a $20 budget alert.

---

Networks are invisible until they fail. This one is built to be seen.
