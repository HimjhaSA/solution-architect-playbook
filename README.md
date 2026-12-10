# Cloud Reference Architectures

Vendor-neutral reference designs for private, public, on-prem and multi-cloud platforms. Each pattern lists when to use it, the trade-offs, and what to define in the HLD/LLD. These are generic patterns, with no client data.

**Author:** Himanshu Jha, Sr. Solution Architect

## Patterns

1. Hub-and-spoke network
2. 3-tier application
3. HA multi-site with DC-DR
4. PITR (point-in-time recovery)
5. Kafka + Debezium CDC
6. OpenStack private cloud
7. Multi-cloud (Azure + AWS + on-prem)
8. Observability (Grafana)

---

## 1. Hub-and-spoke

```mermaid
flowchart LR
  OnPrem[On-prem DC] <-->|VPN / ExpressRoute| Hub
  subgraph Hub[Hub VNet / Shared services]
    FW[Firewall]
    DNS[DNS]
    Bastion[Bastion]
  end
  Hub --- S1[Spoke: Prod]
  Hub --- S2[Spoke: Non-prod]
  Hub --- S3[Spoke: Data]
```

**Use when:** several workloads need shared security, DNS and connectivity with isolation between environments.
**Trade-offs:** the hub is a central point of failure and cost, so deploy it redundantly. Governance is simpler, for example with Azure Network Manager.

## 2. 3-tier application

```mermaid
flowchart LR
  U[Users] --> LB[Load balancer]
  LB --> W[Web tier]
  W --> A[App tier]
  A --> D[(DB tier)]
```

**Use when:** a classic web, app and data split is needed. Keep each tier in its own subnet with security-group rules between tiers.

## 3. HA multi-site with DC-DR

```mermaid
flowchart LR
  subgraph DC[Primary DC: active]
    MLB1[MetalLB] --> K1[K8s cluster A]
    K1 --> DB1[(Primary DB)]
  end
  subgraph DR[DR DC: standby]
    MLB2[MetalLB] --> K2[K8s cluster B]
    K2 --> DB2[(Replica DB)]
  end
  DB1 -- async replication --> DB2
  GSLB[GSLB / DNS failover] --> MLB1
  GSLB -.failover.-> MLB2
```

**Define before building:** RPO and RTO per workload, failover trigger (manual or automatic), failback procedure, and the DR test cadence.

## 4. PITR

```mermaid
flowchart LR
  DB[(Database)] -->|WAL / binlog stream| Archive[(Archive storage)]
  DB -->|periodic base backup| Archive
  Archive --> Restore[Restore to timestamp T]
```

Base backups are combined with continuous log archiving to restore to any moment. Test restores regularly, since a backup that was never restored isn't proven.

## 5. Kafka + Debezium CDC

```mermaid
flowchart LR
  DB1[(Source DB 1)] --> C[Debezium connectors]
  DB2[(Source DB 2)] --> C
  C --> K{{Kafka}}
  K --> S1[Sink: replica DB]
  K --> S2[Sink: analytics]
  K --> S3[Sink: search / cache]
```

**Design notes:** topic per table, schema registry, idempotent sinks, monitoring consumer lag, and a snapshot and re-sync strategy.

## 6. OpenStack private cloud

```mermaid
flowchart TB
  Horizon[Horizon / API] --> Nova[Nova: compute]
  Horizon --> Neutron[Neutron: network]
  Horizon --> Cinder[Cinder: block]
  Horizon --> Glance[Glance: images]
  Keystone[Keystone: identity] --- Horizon
  Cinder --- Ceph[(Ceph)]
  Glance --- Ceph
```

Deployed with Kolla-Ansible and provisioned with Terraform. Covers custom images and multi-tenant isolation.

## 7. Multi-cloud

```mermaid
flowchart LR
  Users --> Edge[Global edge / DNS]
  Edge --> Azure[Azure region]
  Edge --> AWS[AWS region]
  Edge --> OnPrem[On-prem / sovereign]
  Azure <--> AWS
  Azure <--> OnPrem
```

Key decisions: workload placement (data residency, sovereignty, cost), identity federation, network interconnect, and a single IaC and observability plane.

## 8. Observability

Metrics, logs and alerts flow into **Grafana** (with Zabbix or Prometheus as sources), with SLO dashboards per service and alert routing to the on-call team.

---

## Deliverables checklist per engagement

- [ ] Requirement discovery and constraints
- [ ] **HLD**: components, flows, HA/DR, security zones
- [ ] **LLD**: IPs, VLANs, sizing, configs, runbooks
- [ ] **BOQ / BOM** and capacity sizing
- [ ] PoC and acceptance criteria
- [ ] DR test report and go-live sign-off
