@echo off
rem Double-click to run install-windows.ps1 without changing the PowerShell
rem execution policy. Extra arguments are passed on, e.g. install-windows.cmd -Online
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install-windows.ps1" %*
echo.
pause
