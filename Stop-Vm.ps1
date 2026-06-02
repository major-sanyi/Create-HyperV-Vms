#Requires -RunAsAdministrator
#Requires -Modules Hyper-V

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

. .\Variables.ps1

Write-Host "=== Stopping VMs ===" -ForegroundColor DarkMagenta
$vmArray = 1..$VMCount | ForEach-Object { "VM-{0:D3}" -f $_ }
Stop-VM -Name $vmArray -Verbose -Force -TurnOff

Write-Host "All VMs stopped."

