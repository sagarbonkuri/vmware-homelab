# vmware-homelab

My home VMware lab, where I practice ESXi and vCenter administration outside of work.

## What I practice here
- Installing and patching ESXi hosts and vCenter
- VM templates, cloning and guest customization
- Snapshots, vMotion and resource allocation
- Backup and restore testing
- Automating routine checks with PowerCLI

## Scripts
| Script | What it does |
|---|---|
| `Get-VMInventory.ps1` | Exports VM name, power state, host, vCPU, memory, disk usage, guest OS, IP, VMware Tools status and snapshot count to CSV |
| `Get-OldSnapshots.ps1` | Reports snapshots older than N days; can remove them with `-Remove` (use `-WhatIf` first) |

```powershell
Install-Module VMware.PowerCLI -Scope CurrentUser
.\Get-VMInventory.ps1 -Server vcenter.lab.local
.\Get-OldSnapshots.ps1 -Server vcenter.lab.local -OlderThanDays 7
```

## Next for the lab
Add a used server with a BMC and a GPU to practice Linux PXE imaging, Redfish, firmware baselining and burn-in testing.
