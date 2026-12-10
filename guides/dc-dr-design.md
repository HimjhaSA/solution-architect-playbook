# DC-DR Design Guide

How to design an active site plus a disaster-recovery site, from requirements to tested failover.

## 1. Start from RPO and RTO, per workload
| Tier | Example workloads | RPO | RTO | Typical pattern |
|---|---|---|---|---|
| 0 | Identity, core DB | near 0 to 5 min | under 1 h | Sync or near-sync replication, hot standby |
| 1 | Customer-facing apps | 15 min | 2 to 4 h | Async replication, warm standby |
| 2 | Internal apps | 1 to 4 h | 8 to 24 h | Backup restore, pilot light |
| 3 | Dev / test | 24 h | best effort | Rebuild from IaC |

RPO drives the replication method. RTO drives how much runs at DR before the disaster.

## 2. Reference topology
```mermaid
flowchart LR
  subgraph DC[Primary DC: active]
    MLB1[MetalLB VIP] --> K1[Kubernetes cluster A]
    K1 --> DB1[(Primary DB)]
  end
  subgraph DR[DR DC: standby]
    MLB2[MetalLB VIP] --> K2[Kubernetes cluster B]
    K2 --> DB2[(Replica DB)]
  end
  DB1 -- async replication --> DB2
  GSLB[GSLB / DNS failover] --> MLB1
  GSLB -.failover.-> MLB2
```

## 3. Design decisions to record in the HLD
- **Replication:** storage-level, database-native, or application-level; sync vs async and the latency it demands
- **Failover trigger:** manual with a decision owner, or automatic with quorum and a witness to avoid split-brain
- **Traffic switch:** GSLB or DNS TTLs, or BGP; test the TTL you actually set
- **Identity, DNS, certificates and secrets** must exist at DR before anything else
- **Capacity:** DR sized for full load or a stated degraded mode
- **Data consistency:** ordering across databases, queues and object stores
- **Failback:** reverse replication and a controlled cut-back, written down before it is needed

## 4. Runbook skeleton
1. Declare disaster (who decides, criteria)
2. Freeze writes at primary if reachable
3. Promote replica; verify replication position
4. Bring up stateless tiers at DR; verify dependencies
5. Switch traffic
6. Validate with smoke tests and business checks
7. Communicate status; record timeline for the review

## 5. Testing
| Test | Frequency | Pass criteria |
|---|---|---|
| Tabletop | Quarterly | Roles and decisions understood |
| Partial failover (one service) | Quarterly | RTO and RPO met |
| Full DC failover and failback | Annually | RTO and RPO met, no data loss beyond RPO |

A DR plan that has never been executed is a hypothesis.

## 6. Common failure modes
- Replication lag silently exceeds RPO: alert on lag, not just on link state
- DR depends on a service that lives only at primary (DNS, IdP, licence server)
- Split-brain after a network partition: use quorum or fencing
- DR capacity quietly consumed by other workloads
