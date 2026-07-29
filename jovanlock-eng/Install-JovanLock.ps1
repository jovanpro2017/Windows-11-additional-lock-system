$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Security
$installDir = Join-Path $env:LOCALAPPDATA 'JovanLock'
$sourceExe = Join-Path $PSScriptRoot 'JovanLock.exe'
$targetExe = Join-Path $installDir 'JovanLock.exe'

if (-not (Test-Path -LiteralPath $sourceExe)) { throw 'JovanLock.exe is missing from the installation folder.' }
New-Item -ItemType Directory -Path $installDir -Force | Out-Null
Copy-Item -LiteralPath $sourceExe -Destination $targetExe -Force

$totpConfig = Join-Path $installDir 'totpconfig.dat'
if (-not (Test-Path -LiteralPath $totpConfig)) {
    Write-Host ''
    $base32 = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567'
    $secretBytes = New-Object byte[] 32
    $rng = [Security.Cryptography.RandomNumberGenerator]::Create()
    $rng.GetBytes($secretBytes)
    $secret = -join ($secretBytes | ForEach-Object { $base32[$_ % 32] })

    $alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'
    $random = New-Object byte[] 16
    $rng.GetBytes($random)
    $rng.Dispose()
    $recovery = -join ($random | ForEach-Object { $alphabet[$_ % $alphabet.Length] })
    $sha = [Security.Cryptography.SHA256]::Create()
    $recoveryHash = [Convert]::ToBase64String($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($recovery)))
    $sha.Dispose()
    $raw = [Text.Encoding]::UTF8.GetBytes("$secret`n$recoveryHash")
    $protected = [Security.Cryptography.ProtectedData]::Protect($raw, $null, [Security.Cryptography.DataProtectionScope]::CurrentUser)
    [IO.File]::WriteAllBytes($totpConfig, $protected)

    Write-Host ''
    Write-Host 'GOOGLE AUTHENTICATOR SETUP' -ForegroundColor Yellow
    Write-Host '1. Open Google Authenticator on your phone.'
    Write-Host '2. Press +, then choose Enter a setup key.'
    Write-Host '3. Account name: Jovan Lock'
    Write-Host '4. Type of key: Time based'
    Write-Host '5. Enter this setup key:'
    Write-Host $secret -ForegroundColor Cyan
    Write-Host ''
    Write-Host 'IMPORTANT: save this recovery code somewhere away from this computer:' -ForegroundColor Yellow
    Write-Host $recovery -ForegroundColor Red
    Write-Host 'Use it only if you lose access to your phone.'
    Write-Host ''
    Read-Host 'After adding Jovan Lock to Authenticator, press Enter'
}
New-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' -Name 'JovanLock' -Value ('"' + $targetExe + '"') -PropertyType String -Force | Out-Null
Start-Process -FilePath $targetExe
Write-Host 'Jovan Lock is installed. Use the code from Google Authenticator to unlock it.'
