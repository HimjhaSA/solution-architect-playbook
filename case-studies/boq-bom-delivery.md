# Case Study: BOQ / BOM Delivery for Multiple Clients

Prepared per client requirement, from sizing through to deployment, and in use by clients today. Client names and figures are withheld.

## Role
Built the capacity model and produced the BOQ and BOM that clients used to procure, then carried the same numbers into the LLD and the deployment.

## Flow
```mermaid
flowchart LR
  R[Client requirements] --> W[Workload and growth model]
  W --> S[Sizing with HA and DR rules]
  S --> Q[BOQ: what and how many]
  Q --> B[BOM: exact parts, licences, services]
  B --> P[Procurement]
  P --> D[Deployment against the LLD]
  D --> V[Validate delivered vs sized]
```

## What each client received
| Deliverable | Contents |
|---|---|
| Capacity model | Workload inputs, overcommit and fill assumptions, N+1 reserve, growth horizon |
| BOQ | Quantities for compute, storage, network, security, rack and power, split by primary and DR |
| BOM | Part-level list with licences, support and lead times |
| HLD / LLD alignment | Every line in the BOQ traced to a design decision or LLD node |
| Assumptions register | What was assumed, by whom, and what changes the numbers |

## Sizing approach
1. Convert each workload to vCPU, RAM, storage, IOPS and network.
2. Apply stated overcommit ratios (stricter for databases).
3. Add the HA reserve so one node can fail without breaching the target.
4. Convert replicated storage to raw capacity (replication factor and target fill).
5. Add growth headroom for the agreed horizon.
6. Size the DR site against the agreed RPO/RTO and capacity percentage.
7. Round to purchasable node specs and produce the BOQ, then the BOM.

## Why it works
- **Traceable:** every quantity links to a requirement, so reviews are about assumptions, not arithmetic.
- **Honest margins:** reserve, growth and DR are explicit lines, not hidden padding.
- **Single source:** the same model feeds the BOQ, BOM, LLD and the acceptance test.

Related: [BOQ/BOM template](../templates/BOQ-BOM-template.md), [AWS to Azure migration](aws-to-azure-migration.md)
