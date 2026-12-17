@echo off
rem Build the offline USB bundle (needs internet and R 4.6), optionally copy it
rem to a USB stick. Double-click, or pass options, for example:
rem   make-bundle.cmd -Stick D: -Eject
rem   make-bundle.cmd -NoInstallers
rem Options are listed at the top of scripts\make-bundle.ps1.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\make-bundle.ps1" %*
echo.
pause
