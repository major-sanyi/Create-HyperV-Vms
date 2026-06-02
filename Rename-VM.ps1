#Requires -RunAsAdministrator
#Requires -Modules Hyper-V

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

. .\Variables.ps1

# Build guest credential
$SecurePass = ConvertTo-SecureString -String $GuestCredPass -AsPlainText -Force
$GuestCredentials = New-Object System.Management.Automation.PSCredential($GuestCredUser, $SecurePass)

Write-Host "=== Renaming each VM hostname ===" -ForegroundColor Green

# Create the array
$vmArray = 1..$VMCount | ForEach-Object { "VM-{0:D3}" -f $_ }

$vmArray | ForEach-Object {
    $vmName = $_
    $cred = $GuestCredentials
    $tries = 0
    $maxTries = 6
    # Rename hostname and restart
    while ($tries -lt $maxTries) {
        try {
            # While invoke command can run the command at all computers, we would lose the VMName information.
            Invoke-Command -VMName $vmName `
                -Credential $cred `
                -ScriptBlock {
                Rename-Computer -NewName $args[0] -Force -Restart
            } `
                -ArgumentList $vmName
            break
        }
        catch {
            Write-Host "$vmName is sleepy $($_.Exception.Message)" -ForegroundColor DarkBlue
            Start-Sleep -Seconds 5
            $tries += 1
        }
    }
    Write-Host "$vmName was renamed" -ForegroundColor DarkGreen
}

