# BOQ / BOM and Sizing Template

**BOQ** (bill of quantities) states what is needed and how much. **BOM** (bill of materials) names the exact parts. Derive both from the sizing below, not the other way round.

## 1. Workload inputs
| Workload | vCPU | RAM (GB) | Storage (TB) | IOPS | Growth / yr | Notes |
|---|---|---|---|---|---|---|

## 2. Sizing rules (state yours explicitly)
- vCPU overcommit ratio: e.g. 4:1 general, 1:1 databases
- RAM overcommit: e.g. 1:1 for production
- N+1 (or N+2) hosts for HA; capacity to absorb one host failure
- Storage: usable = raw / replication factor (for example 3 for replicated Ceph) x target fill (for example 0.7)
- Growth headroom: 12 to 36 months
- DR site sized at 100% or a stated percentage of production

## 3. Sizing calculation
| Resource | Demand | Overhead | HA reserve | Required | Per-node spec | Nodes |
|---|---|---|---|---|---|---|
| Compute | | | | | | |
| Storage | | | | | | |
| Network (ports, bandwidth) | | | | | | |

## 4. BOQ
| Item | Qty prod | Qty DR | Total |
|---|---|---|---|
| Compute nodes | | | |
| Storage nodes | | | |
| Leaf / spine switches | | | |
| Firewalls / load balancers | | | |
| Rack, power, cabling | | | |

## 5. BOM
| Part number | Description | Qty | Unit cost | Total | Lead time |
|---|---|---|---|---|---|

## 6. Software and licences
| Component | Licence model | Quantity | Support level |
|---|---|---|---|

## 7. Services and effort
Build, migration, training, support, DR testing.

## 8. Assumptions and exclusions
