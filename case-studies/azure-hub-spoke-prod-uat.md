# Case Study: Azure Hub-and-Spoke for Prod and UAT

Target architecture designed for a client with internal and external users, hybrid connectivity to several sites and AWS, and separate production and UAT environments. Client name, addressing, hostnames and sizing are withheld; this is the pattern and the reasoning.

## Requirements that shaped the design
- External users and internal users must both reach the applications, with WAF protection
- Hybrid connectivity from several offices and data centers, plus an existing AWS environment
- Production and UAT isolated from each other, with shared connectivity and security services
- Managed SQL with built-in HA, point-in-time restore and long-term retention
- Central monitoring, security and governance across all subscriptions
- Single primary region, no availability-zone dependency for the VM tier, no DR region in scope

## Architecture
```mermaid
flowchart TB
  Ext[External users] -->|HTTPS 443, public IP| AGW
  Sites[Offices, data centers, factory] -->|Site-to-site IPsec/IKEv2, BGP| VPN
  AWS[AWS VPC] -->|Site-to-site VPN| VPN

  subgraph Conn[Connectivity subscription: hub VNet]
    direction TB
    AGW[Application Gateway WAF_v2: public and private frontends, host-based routing, TLS from Key Vault]
    VPN[VPN Gateway: zone-redundant, active-active, BGP]
    FW[Azure Firewall: FQDN rules, DNS proxy, threat intel, UDR for spoke and on-prem traffic]
    PDNS[Azure Private DNS + DNS Private Resolver]
    BAS[Azure Bastion]
    KV[Key Vault: TLS certificates]
  end

  subgraph Prod[Prod subscription: spoke VNet]
    direction TB
    PW[Web subnet, NSG: internal and external IIS servers]
    PT[Tools subnet, NSG: CI server]
    PSQL[(Azure SQL Managed Instance: HA, PITR, LTR)]
    PRSV[Recovery Services vault, LRS]
  end

  subgraph UAT[UAT subscription: spoke VNet]
    direction TB
    UW[Web subnet, NSG: app and dev servers]
    UT[Tools subnet, NSG: CI server]
    USQL[(Azure SQL Managed Instance)]
    URSV[Recovery Services vault, LRS]
  end

  subgraph Mgmt[Management subscription: monitoring, security, governance]
    direction LR
    MON[Azure Monitor]
    DEF[Defender for Cloud]
    UPD[Update Manager]
    LAW[Log Analytics workspace]
    POL[Policy and RBAC]
    COST[Cost Management]
    SEN[Sentinel, optional]
  end

  AGW --> FW
  VPN --> FW
  FW --> Prod
  FW --> UAT
  Conn <-->|VNet peering| Prod
  Conn <-->|VNet peering| UAT
  Conn -.logs.-> LAW
  Prod -.logs.-> LAW
  UAT -.logs.-> LAW
  Entra[Microsoft Entra ID: SSO, MFA, Conditional Access, PIM] --- Mgmt
```

## Traffic and name resolution
| Flow | Path |
|---|---|
| External user to app | Public DNS record to the Application Gateway public IP, HTTPS 443, WAF, then routed by host name to the right web server |
| Internal user to app | On-prem DNS conditionally forwards the internal zone to the Azure private resolver, which returns the Application Gateway private IP; traffic arrives over the site-to-site VPN |
| Spoke and on-prem traffic | User-defined routes send it through Azure Firewall for inspection and logging |
| Admin access | Azure Bastion only; no public IPs on VMs |

## Key design decisions
| # | Decision | Reasoning |
|---|---|---|
| D1 | Hub-and-spoke with Prod and UAT as separate spokes in separate subscriptions | Isolation, separate RBAC and cost, shared connectivity and security in one hub |
| D2 | Application Gateway WAF_v2 with public and private frontends | One entry point for both user groups, host-based routing, WAF and central TLS |
| D3 | Zone-redundant VPN gateway, active-active with BGP | Resilient hybrid connectivity to multiple sites and AWS; non-zonal SKUs are being retired |
| D4 | Azure Firewall with UDRs | Central inspection, FQDN control and logging for spoke and on-prem traffic |
| D5 | Azure DNS for public, Private DNS plus Private Resolver for internal | Both user groups resolve through Azure; on-prem forwards the internal zone |
| D6 | SQL Managed Instance for the data tier | Built-in HA, PITR and long-term retention without managing database VMs |
| D7 | Dedicated management subscription | Monitoring, security and governance separated from workloads |
| D8 | Management groups with Policy and RBAC at group level | Guardrails inherited by all four subscriptions |
| D9 | No public IPs on workloads; NSGs on every subnet | Reduce attack surface; access via Bastion and the firewall |

## Assumptions and open points (recorded in the HLD)
- One VM per tier with no availability zones in Prod or UAT; add zones later if the HA target requires it
- Locally redundant backup vaults; no DR region in this phase
- Address ranges must not overlap across sites, AWS and Azure
- Internal DNS zone must be conditionally forwarded from on-prem to the private resolver
- Sizing is indicative and is confirmed with a migration assessment

## Subscriptions and governance
Four subscriptions: connectivity, management, production and UAT, under a management-group hierarchy (customer group, platform group, workloads group). Azure Policy and RBAC are assigned at management-group level and inherited. Identity is on Microsoft Entra ID with MFA, Conditional Access and PIM.

Related: [AWS to Azure migration](aws-to-azure-migration.md), [BOQ/BOM delivery](boq-bom-delivery.md), [HLD template](../templates/HLD-template.md)
