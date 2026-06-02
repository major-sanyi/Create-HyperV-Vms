#Requires -RunAsAdministrator
#Requires -Modules Hyper-V

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

. .\Variables.ps1

    Write-Host "`n=== Removing VMs ===" -ForegroundColor Red
    for ($i = 1; $i -le $VMCount; $i++) {
        $vmName = (Get-VMName $i)
        $vhdxDst = Join-Path $VHDXStoragePath "$vmName.vhdx"
        Remove-VM -Name $vmName -Force
        if (Test-Path $vhdxDst) { Remove-Item $vhdxDst -Force }
        Write-Host "  Removed $vmName"
    }
    Write-Host "All VMs removed."
