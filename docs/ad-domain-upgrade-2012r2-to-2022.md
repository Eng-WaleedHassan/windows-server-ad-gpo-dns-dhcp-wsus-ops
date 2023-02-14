# Windows Server 2012 R2 to Windows Server 2022 AD Upgrade Notes

1. Run `dcdiag /v` and `repadmin /replsummary` and clear all existing replication errors first.
2. Confirm SYSVOL uses DFSR (`dfsrmig /getglobalstate` must return `Eliminated`).
3. Build two fresh Windows Server 2022 VMs, join to domain, install AD DS + DNS, and promote.
4. Transfer all five FSMO roles (`Move-ADDirectoryServerOperationMasterRole`) to the new Primary 2022 DC.
5. Update DHCP scope DNS options, FortiGate LDAP servers, and printer/scanner LDAP targets to the new DC IPs.
6. Wait 7 days while monitoring DNS query logs on old 2012 R2 DCs, then demote cleanly and raise Domain/Forest Functional Level.
