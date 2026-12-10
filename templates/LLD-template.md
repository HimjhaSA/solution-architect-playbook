# Low-Level Design (LLD) Template

The build-ready companion to the [HLD](HLD-template.md). An engineer who was not in the workshops should be able to deploy from this document alone.

## 1. Scope and references
HLD version, site(s), environments (prod / DR / non-prod).

## 2. Site and rack layout
| Site | Rack | Device | Role | U position | Power feed |
|---|---|---|---|---|---|

## 3. Network design
### 3.1 VLANs and subnets
| VLAN | Name | CIDR | Gateway | Purpose |
|---|---|---|---|---|
| 10 | mgmt | 10.10.0.0/24 | 10.10.0.1 | Out-of-band and management |
| 20 | storage | 10.20.0.0/24 | | Storage replication |
| 30 | tenant | 10.30.0.0/20 | | Workload traffic |
| 40 | provider / external | | | North-south |

### 3.2 IP plan
| Host / VIP | Interface | IP | VLAN | Notes |
|---|---|---|---|---|

### 3.3 Routing, firewall rules, DNS, load balancer VIPs (for example MetalLB pools)

## 4. Compute and virtualization
| Node | Role | CPU | RAM | Disks | NICs | OS / version |
|---|---|---|---|---|---|---|

## 5. Storage
Pools, replication factor, failure domain, performance tier, backup target.

## 6. Platform configuration
- OpenStack / Kubernetes versions, services enabled, key parameters
- Image and flavor catalogue
- Namespaces, quotas, RBAC, network policies

## 7. Identity and security
Authentication source, roles, certificate authority, secrets handling, hardening baseline.

## 8. Data services
Database topology, replication mode, backup and PITR configuration, Kafka topics and retention.

## 9. Monitoring and logging
Exporters, dashboards, alert rules and thresholds, log retention.

## 10. Build and deployment steps
Ordered runbook with validation after each step.

## 11. Test plan
| Test | Steps | Expected result | Result |
|---|---|---|---|
| Node failure | | Workload reschedules | |
| DC failover | | RTO met | |
| Restore to timestamp | | Data consistent | |

## 12. Operations handover
Runbooks, escalation paths, known limitations.
