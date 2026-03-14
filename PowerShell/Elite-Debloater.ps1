# Elite Windows 11 Debloater for DevOps & Gaming
# Run as Administrator!

# Ensure script runs as admin
if (-not ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Warning "You do not have Administrator rights to run this script! Please re-run as Administrator."
    exit 1
}

Write-Host "Starting ELITE Debloat for DevOps & Gaming..." -ForegroundColor Cyan

# 1. Remove Bloatware (UWP Apps)
$appsToRemove = @(
    'Microsoft.3DBuilder',
    'Microsoft.BingNews',
    'Microsoft.GetHelp',
    'Microsoft.Getstarted',
    'Microsoft.Microsoft3DViewer',
    'Microsoft.MicrosoftOfficeHub',
    'Microsoft.MicrosoftSolitaireCollection',
    'Microsoft.MicrosoftStickyNotes',
    'Microsoft.MixedReality.Portal',
    'Microsoft.OneConnect',
    'Microsoft.People',
    'Microsoft.Print3D',
    'Microsoft.SkypeApp',
    'Microsoft.Wallet',
    'Microsoft.WindowsAlarms',
    'Microsoft.WindowsCamera',
    'microsoft.windowscommunicationsapps',
    'Microsoft.WindowsFeedbackHub',
    'Microsoft.WindowsMaps',
    'Microsoft.WindowsSoundRecorder',
    'Microsoft.Xbox.TCUI',
    'Microsoft.XboxApp',
    'Microsoft.XboxGameOverlay',
    'Microsoft.XboxGamingOverlay',
    'Microsoft.XboxIdentityProvider',
    'Microsoft.XboxSpeechToTextOverlay',
    'Microsoft.YourPhone',
    'Microsoft.ZuneMusic',
    'Microsoft.ZuneVideo',
    'Disney.37853FC22B2CE',
    'Microsoft.Todos',
    'Microsoft.News',
    'Microsoft.GamingApp',
    'Microsoft.BingWeather'
)
foreach ($app in $appsToRemove) {
    Get-AppxPackage -Name $app -AllUsers | Remove-AppxPackage -ErrorAction SilentlyContinue
    Get-AppxProvisionedPackage -Online | Where-Object DisplayName -EQ $app | Remove-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue
}

# 2. Disable Telemetry & Data Collection
Write-Host "Disabling Telemetry & Data Collection..." -ForegroundColor Cyan
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\DataCollection" /v AllowTelemetry /t REG_DWORD /d 0 /f
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection" /v AllowTelemetry /t REG_DWORD /d 0 /f

# 3. Disable Cortana
Write-Host "Disabling Cortana..." -ForegroundColor Cyan
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Search" /v AllowCortana /t REG_DWORD /d 0 /f

# 4. Disable Xbox Services (except Game Bar for gaming)
Write-Host "Disabling Xbox Services..." -ForegroundColor Cyan
Stop-Service -Name XboxGipSvc,XboxNetApiSvc,XboxLiveAuthManager,XboxLiveGameSave -ErrorAction SilentlyContinue
Set-Service -Name XboxGipSvc,XboxNetApiSvc,XboxLiveAuthManager,XboxLiveGameSave -StartupType Disabled -ErrorAction SilentlyContinue

# 5. Disable Background Apps
Write-Host "Disabling Background Apps..." -ForegroundColor Cyan
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications" /v GlobalUserDisabled /t REG_DWORD /d 1 /f

# 6. Optimize Visual Effects for Performance
Write-Host "Optimizing Visual Effects..." -ForegroundColor Cyan
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" /v VisualFXSetting /t REG_DWORD /d 2 /f

# 7. Disable Startup Apps (common offenders)
Write-Host "Disabling Common Startup Apps..." -ForegroundColor Cyan
$startupApps = @('OneDrive', 'Teams', 'Skype', 'Cortana', 'YourPhone')
foreach ($app in $startupApps) {
    Get-CimInstance -ClassName Win32_StartupCommand | Where-Object { $_.Name -like "*$app*" } | Remove-CimInstance
}

# 8. Set Power Plan to High Performance
Write-Host "Setting Power Plan to High Performance..." -ForegroundColor Cyan
powercfg -setactive SCHEME_MIN

# 9. Disable Windows Tips & Suggestions
Write-Host "Disabling Windows Tips & Suggestions..." -ForegroundColor Cyan
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" /v SubscribedContent-338389Enabled /t REG_DWORD /d 0 /f
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" /v SubscribedContent-310093Enabled /t REG_DWORD /d 0 /f

# 10. Clean up Temp Files
# Write-Host "Cleaning up Temp Files..." -ForegroundColor Cyan
# Remove-Item -Path $env:TEMP\* -Recurse -Force -ErrorAction SilentlyContinue

Write-Host "ELITE Debloat Complete! Please reboot for all changes to take effect." -ForegroundColor Green
