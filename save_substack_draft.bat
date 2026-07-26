@echo off
rem One-click launcher: save the next ready article to Substack as a draft from this PC.
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "scripts\save_substack_draft.ps1"
echo.
pause
