<div align="center">

# Solution Architect Playbook

**How I take a platform from requirement to production go-live: HLD, LLD, sizing, HA/DR, automation and validation.**

Sovereign cloud · Private cloud · Public cloud · On-prem · Multi-site · Multi-cloud

*By [Himanshu Jha](https://github.com/HimjhaSA), Sr. Solution Architect. Generic, vendor-neutral material with no client data.*

</div>

---

## 1. System context

The typical estate I design: a primary site and a DR site, a private cloud and Kubernetes platform at each, data streaming between them, and public cloud connected for burst, SaaS and backup.

```mermaid
flowchart TB
  Users[Users and partners] --> Edge[Global edge: DNS / GSLB / WAF]

  subgraph P[Primary site: active]
    direction TB
    PLB[MetalLB / load balancers] --> PK[Kubernetes platform]
    PK --> PD[(Databases)]
    PO[OpenStack private cloud] --- PK
    PC[(Ceph storage)] --- PO
  end

  subgraph D[DR site: standby]
    direction TB
    DLB[MetalLB / load balancers] --> DK[Kubernetes platform]
    DK --> DD[(Replica databases)]
    DO[OpenStack private cloud] --- DK
  end

  subgraph C[Public cloud]
    AZ[Azure: AKS, hub-spoke, DevOps]
    AW[AWS]
  end

  Edge --> PLB
  Edge -.failover.-> DLB
  PD -- CDC: Debezium + Kafka --> DD
  PD -- PITR archive --> Arch[(Immutable backup)]
  P <-->|VPN / private link| C
  Obs[Grafana + metrics + logs + alerts] --- P
  Obs --- D
  Obs --- C
```

## 2. Engagement lifecycle

```mermaid
flowchart LR
  A[Discover] --> B[HLD]
  B --> C[LLD]
  C --> D[Size: BOQ / BOM]
  D --> E[PoC]
  E --> F[Build and automate]
  F --> G[Validate: HA, DR, PITR]
  G --> H[Go-live and handover]
```

| Phase | Output | Where in this repo |
|---|---|---|
| Discover | Requirements, constraints, RPO/RTO, success criteria | [HLD template](templates/HLD-template.md) |
| HLD | Architecture, key decisions, NFR design | [HLD template](templates/HLD-template.md) |
| LLD | VLANs, IP plan, node specs, runbooks, test plan | [LLD template](templates/LLD-template.md) |
| Size | Capacity model, BOQ, BOM | [BOQ/BOM template](templates/BOQ-BOM-template.md) |
| Build | IaC and platform configuration | [`iac/`](iac) |
| Validate | DR failover and restore-to-time tests | [DC-DR guide](guides/dc-dr-design.md), [PITR guide](guides/pitr-design.md) |

## 3. Architecture patterns

| Pattern | Use when | Key trade-off | Detail |
|---|---|---|---|
| **HA multi-site with DC-DR** | Workloads must survive a site loss | Replication cost and complexity vs RPO/RTO | [DC-DR guide](guides/dc-dr-design.md) |
| **PITR** | Protect against logical corruption and human error | Storage and restore-test effort vs recoverability | [PITR guide](guides/pitr-design.md) |
| **Hub-and-spoke network** | Shared security and connectivity across environments | Hub is a shared dependency, so build it redundantly | HLD decision D2 |
| **3-tier application** | Classic web, app and data separation | Simple and well understood, but scales by tier | LLD network section |
| **Private cloud on OpenStack** | Sovereignty, multi-tenancy, cost control at scale | You own the operations | [`iac/openstack-terraform-kolla`](iac/openstack-terraform-kolla) |
| **Bare-metal Kubernetes with MetalLB** | On-prem services need stable VIPs | L2 mode is simple, BGP scales better | [`iac/metallb-ha`](iac/metallb-ha) |
| **CDC streaming (Kafka + Debezium)** | Real-time replication and integration across databases | Operational overhead and ordering design | [`iac/kafka-debezium-cdc`](iac/kafka-debezium-cdc) |
| **Multi-cloud** | Residency, resilience or best-of-breed needs | Identity, networking and tooling sprawl | HLD decisions D1 to D5 |

## 4. Case studies

Delivered for multiple clients and running in production. Client names and figures are withheld.

| Case study | What it shows |
|---|---|
| [AWS to Azure migration architecture](case-studies/aws-to-azure-migration.md) | Landing zone, coexistence connectivity, replication, wave-based cut-over and rollback |
| [BOQ / BOM delivery](case-studies/boq-bom-delivery.md) | Capacity model to BOQ to BOM, with HA, DR and growth made explicit |
| [Azure hub-and-spoke for Prod and UAT](case-studies/azure-hub-spoke-prod-uat.md) | Hybrid connectivity, WAF entry for internal and external users, central firewall and DNS, SQL MI, management subscription |

## 5. How I record decisions

Every significant choice gets a short decision record in the HLD, so the reasoning survives the project.

```text
Decision:      Use asynchronous database replication to the DR site
Context:       RPO 5 min, inter-site latency 18 ms, writes are latency-sensitive
Options:       Synchronous / asynchronous / backup-restore only
Chosen:        Asynchronous, with lag alerting
Trade-offs:    Possible loss up to RPO on failover; no write latency penalty
Revisit when:  Latency drops below 5 ms or RPO tightens to near zero
```

## 6. Non-functional checklist

- [ ] Availability target and failure domains defined per tier
- [ ] RPO/RTO set per workload and proven by test
- [ ] Capacity covers N+1 and 12 to 36 months of growth
- [ ] Security zones, identity, encryption and secrets designed
- [ ] Observability: dashboards, alerts and SLOs before go-live
- [ ] Everything reproducible from code (Terraform, Ansible, Kubernetes manifests)
- [ ] Runbooks written and DR tested

## 7. Repository map

```text
.
├── templates/
│   ├── HLD-template.md
│   ├── LLD-template.md
│   └── BOQ-BOM-template.md
├── case-studies/
│   ├── aws-to-azure-migration.md
│   ├── azure-hub-spoke-prod-uat.md
│   └── boq-bom-delivery.md
├── guides/
│   ├── dc-dr-design.md
│   └── pitr-design.md
└── iac/
    ├── openstack-terraform-kolla/   Terraform tenant bootstrap + Kolla-Ansible globals
    ├── metallb-ha/                  MetalLB L2 pool for bare-metal Kubernetes
    └── kafka-debezium-cdc/          Docker Compose CDC lab + connector
```

> The code in `iac/` is sample material. Review and adapt every value (addresses, credentials, versions) before using it anywhere real.
