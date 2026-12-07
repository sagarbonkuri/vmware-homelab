<#
.SYNOPSIS
  Finds VM snapshots older than N days, and optionally removes them.
.DESCRIPTION
  Old snapshots grow delta disks and slow down VMs and backups.
  By default this only REPORTS. Use -Remove to delete, and add -WhatIf first
  to preview what would be removed.
.EXAMPLE
  .\Get-OldSnapshots.ps1 -Server vcenter.lab.local -OlderThanDays 7
  .\Get-OldSnapshots.ps1 -Server vcenter.lab.local -OlderThanDays 7 -Remove -WhatIf
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][string]$Server,
    [int]$OlderThanDays = 7,
    [switch]$Remove
)

Connect-VIServer -Server $Server | Out-Null
$cutoff = (Get-Date).AddDays(-$OlderThanDays)

$old = Get-VM | Get-Snapshot | Where-Object { $_.Created -lt $cutoff }

$old | Select-Object VM, Name, Created, @{n='SizeGB';e={[math]::Round($_.SizeGB, 1)}} |
    Sort-Object Created | Format-Table -AutoSize

if ($Remove) {
    foreach ($snap in $old) {
        if ($PSCmdlet.ShouldProcess("$($snap.VM) / $($snap.Name)", "Remove snapshot")) {
            Remove-Snapshot -Snapshot $snap -Confirm:$false
        }
    }
}

Disconnect-VIServer -Server $Server -Confirm:$false
