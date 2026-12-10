# High-Level Design (HLD) Template

Use this for every engagement. Keep it to the decisions a stakeholder must approve; push configs and addressing into the [LLD](LLD-template.md).

## 1. Document control
| Field | Value |
|---|---|
| Client / project | |
| Version / date | |
| Author / reviewers | |
| Status | Draft / Approved |

## 2. Business context
- Problem statement and drivers (sovereignty, cost, resilience, compliance)
- Scope: in / out
- Success criteria and acceptance tests

## 3. Requirements
| ID | Type | Requirement | Priority |
|---|---|---|---|
| FR-01 | Functional | | Must |
| NFR-01 | Availability | e.g. 99.95% | Must |
| NFR-02 | RPO / RTO | e.g. RPO 5 min, RTO 1 h | Must |
| NFR-03 | Security / compliance | | Must |

## 3.1 Constraints and assumptions
Data residency, existing platforms, licensing, timelines, skills.

## 4. Architecture overview
- Context diagram (users, systems, boundaries)
- Logical diagram (tiers, services, data flows)
- Deployment model: on-prem / private / public / hybrid / multi-cloud
- Site topology: single site, multi-site active-active, active-passive DC-DR

## 5. Key design decisions
| # | Decision | Options considered | Chosen | Rationale / trade-offs |
|---|---|---|---|---|
| D1 | Compute platform | | | |
| D2 | Network model (hub-spoke / flat) | | | |
| D3 | Storage | | | |
| D4 | HA approach | | | |
| D5 | DR / backup | | | |

## 6. Non-functional design
- **High availability:** failure domains, redundancy per tier, load balancing
- **Disaster recovery:** RPO/RTO, replication method, failover/failback, test cadence (see [DC-DR guide](../guides/dc-dr-design.md))
- **Backup and recovery:** retention, PITR, restore testing (see [PITR guide](../guides/pitr-design.md))
- **Security:** identity, network zoning, encryption, secrets, logging, zero-trust
- **Observability:** metrics, logs, alerts, SLOs
- **Capacity and scaling:** growth assumptions, sizing summary (see [BOQ/BOM](BOQ-BOM-template.md))

## 7. Integration
External systems, identity providers, DNS, monitoring, ticketing.

## 8. Delivery plan
Phases, milestones, PoC scope, cut-over and rollback plan, go-live criteria.

## 9. Risks and open items
| Risk | Impact | Mitigation | Owner |
|---|---|---|---|
