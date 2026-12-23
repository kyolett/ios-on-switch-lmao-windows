@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Start-Installer.ps1" -CheckOnly
pause
