<#
.SYNOPSIS
    Windows Host Bootstrap Script for WSL2 Development Environments.
.DESCRIPTION
    Validates privileges, enables WSL capabilities, provisions host apps via WinGet, 
    and provisions the base Ubuntu installation.
#>

$ErrorActionPreference = "Stop"

function Write-Log ($message, $level = "INFO") {
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    
    # Resolve color before outputting
    $color = "Green"
    if ($level -eq "ERROR") { $color = "Red" }
    elseif ($level -eq "WARN") { $color = "Yellow" }
    
    Write-Host "[$timestamp] [$level] $message" -ForegroundColor $color
}

# 1. Enforce Administrative Privileges
$identity = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = New-Object Security.Principal.WindowsPrincipal($identity)
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Log "This script must be executed as an Administrator. Relaunching..." "ERROR"
    Exit 1
}

Write-Log "Starting Windows Host Bootstrapping Pipeline..."

# 2. Enable WSL2 and Virtual Machine Platform Optional Features
Write-Log "Validating Windows Optional Features status..."
$wslFeatures = @("Microsoft-Windows-Subsystem-Linux", "VirtualMachinePlatform")
$rebootRequired = $false

foreach ($feature in $wslFeatures) {
    $status = Get-WindowsOptionalFeature -Online -FeatureName $feature
    if ($status.State -ne "Enabled") {
        Write-Log "Enabling feature: $feature" "WARN"
        Enable-WindowsOptionalFeature -Online -FeatureName $feature -NoRestart
        $rebootRequired = $true
    }
}

if ($rebootRequired) {
    Write-Log "================================================================" "WARN"
    Write-Log "CRITICAL: Windows features have been modified." "WARN"
    Write-Log "A system reboot is required before configuration can proceed." "WARN"
    Write-Log "Please reboot your machine, then execute this script again." "WARN"
    Write-Log "================================================================" "WARN"
    Exit 0
}

# 3. Install Applications via WinGet Manifest
$manifestPath = Join-Path $PSScriptRoot "winget.json"
if (Test-Path $manifestPath) {
    Write-Log "Importing host packages using WinGet manifest..."
    winget import -i $manifestPath --accept-source-agreements --accept-package-agreements
} else {
    Write-Log "winget.json manifest not found at $manifestPath" "ERROR"
    Exit 1
}

# 4. Install and Ensure WSL Ubuntu Distribution
Write-Log "Verifying Ubuntu WSL image availability..."
$installedDistros = wsl --list --quiet
if ($installedDistros -notcontains "Ubuntu") {
    Write-Log "Ubuntu distro not detected. Beginning background installation..."
    wsl --install -d Ubuntu --no-launch
    Write-Log "Ubuntu package staged successfully."
} else {
    Write-Log "Ubuntu distribution is already registered on this subsystem."
}

Write-Log "================================================================"
Write-Log "Windows host bootstrapping phase complete!"
Write-Log "NEXT STEPS:"
Write-Log "1. Launch 'Ubuntu' from your Start Menu to configure your UNIX user details."
Write-Log "2. Open Docker Desktop once to clear the initial setup wizard hooks."
Write-Log "3. Once in the Ubuntu shell, pivot to the repository context and run the Linux bootstrap layer."
Write-Log "================================================================"