#Requires -RunAsAdministrator
#Requires -Modules Hyper-V

. .\Variables.ps1

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

. .\Variables.ps1

# ── Validate template VHDX ────────────────────────────────────────────────────
if (-not (Test-Path $VHDXTemplatePath)) {
    throw "Template VHDX not found: '$VHDXTemplatePath'.  " +
          "Please set `$VHDXTemplatePath to a valid sysprepped VHDX."
}

function Get-VMName ([int]$Index) { "{0}-{1:D3}" -f $VMPrefix, $Index }

# ── Ensure storage directories exist ─────────────────────────────────────────
foreach ($dir in @($VMStoragePath, $VHDXStoragePath)) {
    if (-not (Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
        Write-Host "Created directory: $dir"
    }
}

Write-Host "`n=== Creating $VMCount VMs ===" -ForegroundColor Cyan

$createdVMs = [System.Collections.Generic.List[string]]::new()

for ($i = 1; $i -le $VMCount; $i++) {
    $vmName  = Get-VMName $i
    $vhdxDst = Join-Path $VHDXStoragePath "$vmName.vhdx"

    Write-Host "[$i/$VMCount] Creating $vmName ..." -NoNewline

    # Create a differencing disk from the template (fast, space-efficient)
    New-VHD -Path $vhdxDst -ParentPath $VHDXTemplatePath -Differencing | Out-Null

    # Create Generation 2 VM (UEFI; use Generation 1 if your template requires it)
    New-VM -Name $vmName `
           -Generation 2 `
           -MemoryStartupBytes $MemoryBytes `
           -VHDPath $vhdxDst `
           -SwitchName $SwitchName `
           -Path $VMStoragePath | Out-Null

    # Disable Secure Boot (required for most non-Windows guests; adjust as needed)
    Set-VMFirmware -VMName $vmName -EnableSecureBoot On
    Set-VMProcessor -VMName $vmName -Count 2 -Reserve 10 -Maximum 75 -RelativeWeight 200
    # Enable Guest Services (needed for file copy; PowerShell Direct works without it)
    Enable-VMIntegrationService -VMName $vmName -Name "Guest Service Interface"

    Write-Host " done." -ForegroundColor Green
    $createdVMs.Add($vmName)
}

Write-Host "All VMs created."
