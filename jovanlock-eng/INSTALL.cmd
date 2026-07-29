@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Install-JovanLock.ps1"
if errorlevel 1 (
  echo.
  echo Installation failed. Make sure every file was extracted into the same folder.
)
echo.
pause
