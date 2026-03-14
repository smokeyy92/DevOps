# Elite DevOps Setup Script for Windows
# This script installs essential tools and an elite terminal environment.
# Run as Administrator for best results.

# Ensure script runs as admin
if (-not ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Warning "You do not have Administrator rights to run this script! Please re-run as Administrator."
    exit 1
}

# Update PowerShellGet and NuGet
Write-Host "Updating PowerShellGet and NuGet..." -ForegroundColor Cyan
Install-PackageProvider -Name NuGet -Force -Scope CurrentUser
Set-PSRepository -Name 'PSGallery' -InstallationPolicy Trusted
Update-Module -Name PowerShellGet -Force -ErrorAction SilentlyContinue

# Install Chocolatey (if not installed)
if (!(Get-Command choco -ErrorAction SilentlyContinue)) {
    Write-Host "Installing Chocolatey..." -ForegroundColor Cyan
    Set-ExecutionPolicy Bypass -Scope Process -Force
    [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072
    Invoke-Expression ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
}

# Refresh environment variables
$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")

# List of essential tools
$packages = @(
    'git',
    'curl',
    'wget',
    '7zip',
    'python',
    'nodejs',
    'docker-desktop',
    'vscode',
    'terraform',
    'kubectl',
    'azure-cli',
    'awscli',
    'googlecloudsdk',
    'openssh',
    'oh-my-posh',
    'fzf',
    'neovim',
    'starship',
    'windows-terminal'
)

Write-Host "Installing essential tools via Chocolatey..." -ForegroundColor Cyan
foreach ($pkg in $packages) {
    choco install $pkg -y --ignore-checksums
}

# Set up Windows Terminal as default
Write-Host "Setting Windows Terminal as default..." -ForegroundColor Cyan
$terminalPath = (Get-Command wt.exe).Source
if ($terminalPath) {
    # Set as default terminal (Windows 11+)
    try {
        $null = Start-Process -FilePath $terminalPath -ArgumentList "--set-default-terminal" -Wait -ErrorAction Stop
    } catch {
        Write-Warning "Could not set Windows Terminal as default. Please set manually if needed."
    }
}

# Install Oh My Posh theme
Write-Host "Configuring Oh My Posh..." -ForegroundColor Cyan
if (!(Test-Path "$env:POSH_THEMES_PATH")) {
    oh-my-posh get themes --destination "$env:USERPROFILE\\.poshthemes"
}

# Set up PowerShell profile for elite prompt
$profilePath = "$env:USERPROFILE\Documents\PowerShell\Microsoft.PowerShell_profile.ps1"
if (!(Test-Path $profilePath)) {
    New-Item -ItemType File -Path $profilePath -Force | Out-Null
}

Add-Content $profilePath @"
# Elite PowerShell Profile
Import-Module oh-my-posh
Set-PoshPrompt -Theme jandedobbeleer
"@

Write-Host "Elite DevOps environment setup complete! Please restart your terminal." -ForegroundColor Green
