@echo off
rem PowerShell version of make-bundle.cmd: builds the offline USB bundle and
rem optionally copies it to a USB stick. Needs internet and R 4.6. Options are
rem listed at the top of scripts\make-bundle.ps1, for example:
rem   make-bundle-powershell.cmd -Stick D: -Eject
rem   make-bundle-powershell.cmd -NoInstallers
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\make-bundle.ps1" %*
echo.
pause
