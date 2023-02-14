# Tier-0 / Tier-1 / Tier-2 GPO Logon Restrictions
Never allow Domain Admins to log onto Tier-2 user laptops or Tier-1 member servers interactively. Enforce via GPO under `Computer Configuration -> Windows Settings -> Security Settings -> Local Policies -> User Rights Assignment`:
- `Deny log on locally`: `Domain Admins`, `Enterprise Admins`
- `Deny log on through Remote Desktop Services`: `Domain Admins`, `Enterprise Admins`
- `Deny access to this computer from the network`: `Domain Admins` (on Tier-2 workstations)
