<#
.SYNOPSIS
  Exports a VM inventory from vCenter or a standalone ESXi host.
.DESCRIPTION
  Requires VMware PowerCLI:  Install-Module VMware.PowerCLI -Scope CurrentUser
.EXAMPLE
  .\Get-VMInventory.ps1 -Server vcenter.lab.local
#>
param(
    [Parameter(Mandatory)][string]$Server,
    [string]$OutFile = ".\VMInventory_$(Get-Date -Format yyyyMMdd).csv"
)

Connect-VIServer -Server $Server | Out-Null

$inventory = Get-VM | ForEach-Object {
    $vm = $_
    [pscustomobject]@{
        Name        = $vm.Name
        PowerState  = $vm.PowerState
        Host        = $vm.VMHost.Name
        vCPU        = $vm.NumCpu
        MemoryGB    = $vm.MemoryGB
        UsedSpaceGB = [math]::Round($vm.UsedSpaceGB, 1)
        GuestOS     = $vm.Guest.OSFullName
        IPAddress   = ($vm.Guest.IPAddress -join ', ')
        ToolsStatus = $vm.ExtensionData.Guest.ToolsStatus
        Snapshots   = (Get-Snapshot -VM $vm | Measure-Object).Count
    }
}

$inventory | Sort-Object Host, Name | Format-Table -AutoSize
$inventory | Export-Csv -Path $OutFile -NoTypeInformation
Write-Host "Inventory saved to $OutFile"
Disconnect-VIServer -Server $Server -Confirm:$false
