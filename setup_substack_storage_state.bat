@echo off
rem One-click launcher for the Substack login setup (safe: only runs the PowerShell script).
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "scripts\setup_substack_storage_state.ps1"
echo.
pause
