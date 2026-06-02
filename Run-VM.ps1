#Requires -RunAsAdministrator
#Requires -Modules Hyper-V


Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

. .\Variables.ps1

$SecurePass = ConvertTo-SecureString -String $GuestCredPass -AsPlainText -Force
$cred = New-Object System.Management.Automation.PSCredential(
    $GuestCredUser, $SecurePass)

Write-Host "=== running Hello World on each VM ===" -ForegroundColor Yellow

$vmArray = 1..$VMCount | ForEach-Object { "VM-{0:D3}" -f $_ }

Invoke-Command -VMName $vmArray -Credential $cred -ScriptBlock {
    $maxWaitSec = 60
    $elapsed = 0
    $interval = 10
    while ($elapsed -lt $maxWaitSec) {
        try {
            $msg = "Hello, World! from $env:ComputerName"
            Write-Output $msg
            break
        }
        catch {
            Write-Host "$env:ComputerName is sleepy $($_.Exception.Message)" -ForegroundColor DarkBlue
            Start-Sleep -Seconds $interval
            $elapsed += $interval
        }
    } 
}
