$ErrorActionPreference = 'SilentlyContinue'
$installDir = Join-Path $env:LOCALAPPDATA 'JovanLock'
Remove-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' -Name 'JovanLock'
Get-Process -Name 'JovanLock' | Stop-Process -Force
Start-Sleep -Milliseconds 400
Remove-Item -LiteralPath $installDir -Recurse -Force
Write-Host 'Jovan Lock was removed from this Windows account.'
