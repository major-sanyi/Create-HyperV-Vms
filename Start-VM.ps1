#Requires -RunAsAdministrator
#Requires -Modules Hyper-V

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

. .\Variables.ps1

Write-Host "=== Starting $VMCount VMs ===" -ForegroundColor Magenta

$vmArray = 1..$VMCount | ForEach-Object { "VM-{0:D3}" -f $_ }

Start-VM -Name $vmArray -Verbose
Write-Host "All VMs started.`n" -ForegroundColor Green