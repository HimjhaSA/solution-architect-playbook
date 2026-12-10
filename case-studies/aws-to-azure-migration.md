# Case Study: AWS to Azure Migration Architecture

Delivered for multiple clients and running in production today. Client names, environments and figures are withheld; this documents the architecture and the method I use.

## Role
Architecture owner: discovery, HLD and LLD, landing zone design, migration wave planning, cut-over and handover.

## Target architecture
```mermaid
flowchart LR
  subgraph AWS[AWS source]
    EC2[EC2 workloads]
    RDS[(Databases)]
    S3[(Object storage)]
  end
  subgraph Link[Coexistence connectivity]
    VPN[Site-to-site VPN / private link]
  end
  subgraph AZ[Azure target]
    direction TB
    Hub[Hub VNet: firewall, DNS, bastion]
    Prod[Spoke: production]
    Data[Spoke: data]
    NonProd[Spoke: non-prod]
    Hub --- Prod
    Hub --- Data
    Hub --- NonProd
    ANM[Azure Network Manager: central governance]
    ANM --- Hub
  end
  EC2 -- replication --> Prod
  RDS -- database migration --> Data
  S3 -- data transfer --> Data
  AWS --- VPN --- AZ
  Mon[Monitoring: Grafana / Azure Monitor] --- AZ
```

## Method
| Phase | What happens | Output |
|---|---|---|
| 1. Assess | Inventory servers, dependencies, data volumes, licences, compliance needs | Application and dependency map, 6R decision per workload (rehost, replatform, refactor, retire, retain, repurchase) |
| 2. Design | Landing zone: hub-and-spoke, identity, policy, network governance with Azure Network Manager, logging | HLD, LLD |
| 3. Size and cost | Map instance types to Azure SKUs, right-size, reserved capacity | BOQ with Azure sizing and cost model |
| 4. Connect | VPN or private link between AWS and Azure for the coexistence period | Tested, monitored connectivity |
| 5. Replicate | Continuous replication of servers (for example with Hystax) and native database migration | Workloads staged in Azure, lag monitored |
| 6. Migrate in waves | Pilot wave, then grouped waves by dependency | Cut-over runbooks per wave |
| 7. Validate | Functional, performance and security checks; rollback window | Sign-off per wave |
| 8. Optimise | Right-size, remove AWS remnants, backup and DR on Azure | Decommission plan |

## Design points that matter
- **Dependencies first.** Move tightly coupled systems in the same wave or keep latency within limits across the link.
- **Identity and DNS before workloads.** Both must resolve in Azure before any server lands.
- **Cut-over by replication lag, not by time.** Cut over when the lag is near zero and the business window is open.
- **Rollback is a design requirement.** Keep the source intact and replication reversible until sign-off.
- **Landing zone governance.** Central network and policy so each spoke is consistent (Azure Network Manager).
- **Backup and DR from day one** on Azure rather than as a later phase.

## Outcome
Workloads running on Azure with minimal downtime, security compliance and cost optimisation, and documented HLD/LLD, runbooks and handover for each client.

Related: [BOQ/BOM delivery](boq-bom-delivery.md), [HLD template](../templates/HLD-template.md), [BOQ/BOM template](../templates/BOQ-BOM-template.md)
