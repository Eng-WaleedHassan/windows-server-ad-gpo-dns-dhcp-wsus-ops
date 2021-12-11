# Windows Server Active Directory, GPO, DNS, DHCP, DFS-R & WSUS Operations

Comprehensive PowerShell administration and hardening suite for **Windows Server 2012 R2 / 2016 / 2019 / 2022** covering **AD DS Health & Replication**, **Tier-0/1/2 OU Isolation**, **Kerberoasting & krbtgt Security Audits**, **GPO Orphan Cleanup**, **DHCP Failover & DNS Audits**, **AD FS-to-Entra Inventory**, and **WSUS Patch Compliance**.

## Reference Architecture

![Windows Server AD Architecture](docs/images/architecture.png)

## Implementation Workflow

![Windows Server Upgrade & Ops Flow](docs/images/deployment-flow.png)

## Quick Start

```powershell
# 1. Daily Domain Controller & Replication Health Audit
./active-directory/Invoke-ADHealthAndReplicationAudit.ps1 -OutputJson "./reports/ad-health.json"

# 2. AD Security Hygiene (Kerberoastable accounts, Delegation, krbtgt age)
./active-directory/Audit-ADSecurityPosture.ps1 -OutputJson "./reports/ad-security.json"

# 3. DHCP Failover & Scope Utilization Check
./wsus-and-network/Audit-DHCPFailoverAndDNS.ps1 -OutputJson "./reports/dhcp-audit.json"
```


## Field Notes & Production Gotchas

- In multi-site domains, enabling DNS scavenging on more than one DC causes intermittent record deletion; keep scavenging active on a single PDC-adjacent DC and verify DHCP lease duration exceeds the No-Refresh + Refresh interval.

## Real-World Enterprise Context (Saudi Arabia & Egypt)

Multi-site Active Directory forest spanning Riyadh HQ (2x Win2022 DCs, `10.10.10.0/24`), Jeddah Branch (`10.30.10.0/24`), and Cairo Operations (`10.20.10.0/24`) over redundant IPsec/MPLS links, aligned with NCA ECC access-control baselines and Sunday–Thursday 08:00–17:00 business hours.

## Prerequisites & Target Environment

| Requirement | Specification |
|---|---|
| **OS & Role** | Windows Server 2022 Standard/Datacenter (AD DS, DNS, DHCP, WSUS) |
| **Privileges** | Domain Admin / Enterprise Admin (PAW jump host only) + Break-Glass account |
| **PowerShell** | PowerShell 5.1/7+ with RSAT (`ActiveDirectory`, `GroupPolicy`, `DnsServer`, `DhcpServer`) |
| **Ports** | TCP/UDP 53 (DNS), 88 (Kerberos), 135/49152-65535 (RPC), 389/636 (LDAP/S), 445 (SMB) |

## Quick-Start Implementation Steps

1. **Clone & Review Parameters:**
   ```bash
   git clone https://github.com/Eng-WaleedHassan/windows-server-ad-gpo-dns-dhcp-wsus-ops.git
   cd windows-server-ad-gpo-dns-dhcp-wsus-ops
   ```
2. **Run PowerShell Automation & Compliance Audits:**
   ```powershell
   .\active-directory\Audit-ADSecurityPosture.ps1
   .\active-directory\Clean-StaleADObjects.ps1
   .\active-directory\Export-ADFSApplicationsForEntraMigration.ps1
   ```

## Post-Deployment Verification Commands

```bash
repadmin /replsummary && repadmin /showrepl * /errorsonly
dcdiag /e /c /v /q
Get-DhcpServerv4Failover | Format-Table Name, State, Mode, PartnerServer
```

## KSA & Egypt Multi-Site Topology & IP Plan

![windows-server-ad-gpo-dns-dhcp-wsus-ops Topology](docs/images/topology-and-matrix.png)

## Enterprise IP Addressing & VLAN Allocation Plan (KSA & Egypt)

| Site / Segment | Subnet / CIDR | VLAN | Purpose & Security Zone |
|---|---|---|---|
| **Riyadh HQ — Core Servers & AD** | `10.10.10.0/24` | VLAN 10 | Domain Controllers, AD CS PKI, DNS/DHCP, Management |
| **Riyadh HQ — ERP & App Tier** | `10.10.20.0/24` | VLAN 20 | SQL Always On, VMware vCenter, ERP/SharePoint/RDS |
| **Riyadh HQ — Backup & Storage** | `10.10.30.0/24` | VLAN 30 | Veeam v12 Hardened Linux Immutable Repo, iSCSI/vSAN |
| **Cairo Operations / DR Site** | `10.20.10.0/24` | VLAN 10 | Cairo Local DC, Branch File Sync, Secondary Firewall |
| **Regional Branches (Jeddah/Dammam/Alex)** | `10.30.0.0/16` | VLAN 40 | Branch Users, POS/Kiosk, Branch Switching & Wi-Fi |
| **Azure UAE North Hub & Spokes** | `10.100.0.0/16` | Cloud VNet | GatewaySubnet, Azure Firewall, Private Endpoints, AVD |
| **Isolated OT / Medical IoT / Quarantine** | `10.90.0.0/24` | VLAN 90/999 | Zero-Trust Isolated Zone (No Direct Internet Egress) |


## Notion Workspace Integration

Import the bundled `notion/` folder (`notion/Notion-Project-Hub.md` + `notion/implementation-tasks.csv`) directly into **Notion** (*Settings → Import → Markdown & CSV*) for an interactive project hub and task board.

## Author, Services & Direct Contact

**Waleed Abdel Wanis Hassan Hassanin** — *Senior IT Infrastructure & Systems Engineer | Founder of ServaSpace*  
12+ years of hands-on enterprise experience across **Saudi Arabia (Riyadh — Council of Cooperative Societies, 2015–2024; Al Sabiqat Technical Consultant, 2024–Present)** and **Egypt (Cairo — Independent Senior Consultant & Founder of ServaSpace)**.

- **Personal CV & Portfolio Website:** [https://waleedhassan.servaspace.com](https://waleedhassan.servaspace.com) *(Official ATS Executive CV & PDF)*
- **Enterprise IT & Cloud Services:** [https://servaspace.com](https://servaspace.com)
- **WhatsApp (Primary):** [+20 103 7777 823](https://wa.me/201037777823)
- **WhatsApp (Secondary):** [+20 155 44 82 882](https://wa.me/201554482882)
- **LinkedIn:** [https://www.linkedin.com/in/Eng-WaleedHassan](https://www.linkedin.com/in/Eng-WaleedHassan)
- **GitHub:** [https://github.com/Eng-WaleedHassan](https://github.com/Eng-WaleedHassan)
- **Email:** [eng.waleedhassan12@gmail.com](mailto:eng.waleedhassan12@gmail.com)
- **Certifications:** Fortinet NSE 4 FortiOS (2026) | Microsoft SC-300, AZ-104, MD-102 (2026) | Cisco CCNP Enterprise | MCSE (Cloud, Productivity, SharePoint, Server) | MCSA | Veeam & VMware Enterprise Specialist
