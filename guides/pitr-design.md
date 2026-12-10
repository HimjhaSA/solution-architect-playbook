# PITR (Point-in-Time Recovery) Design Guide

PITR lets you restore a database to any chosen moment, not just to the last backup. It protects against logical damage (bad deploys, accidental deletes, corruption) that replication would faithfully copy.

## 1. How it works
```mermaid
flowchart LR
  DB[(Database)] -->|continuous WAL / binlog archive| Archive[(Archive storage)]
  DB -->|periodic base backup| Archive
  Archive --> Restore[Restore base backup, replay logs to timestamp T]
```

A base backup gives a starting point. Archived transaction logs let you replay forward to the exact second you want.

## 2. Design decisions
| Decision | Guidance |
|---|---|
| Base backup frequency | Daily is common; shorter means faster restores |
| Log archive interval | Drives RPO; archive continuously, alert on gaps |
| Retention window | Match business need and compliance, for example 7 to 35 days online |
| Storage location | Separate failure domain from the database; copy to the DR site |
| Encryption | Encrypt at rest and in transit; protect keys separately |
| Immutability | Object lock or WORM to resist ransomware and mistakes |
| Restore target | Restore to a new instance first; never overwrite blindly |

## 3. Restore procedure (skeleton)
1. Identify the target time just before the damage
2. Provision a clean instance
3. Restore the latest base backup before that time
4. Replay archived logs up to the target time
5. Validate data with agreed checks
6. Cut over, or extract the missing rows and merge them

## 4. Validate it
- Run a scheduled automated restore test and record the measured restore time
- Check backup size and log-archive continuity daily
- Time the full restore against the RTO

## 5. PITR versus DR replication
| | Replication / DR | PITR |
|---|---|---|
| Protects against | Site or node loss | Logical corruption, human error |
| Copies a bad change? | Yes | No, restore to before it |

Use both: replication for availability, PITR for recoverability.
