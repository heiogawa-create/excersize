@echo off
rem One-click launcher for the note login setup (safe: only runs the PowerShell script).
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "scripts\setup_note_storage_state.ps1"
echo.
pause
