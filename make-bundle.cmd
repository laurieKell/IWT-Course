@echo off
rem Build the offline USB bundle (needs internet and R 4.6), optionally copy it
rem to a USB stick. Double-click it, or pass options, for example:
rem   make-bundle.cmd --stick=D: --eject
rem   make-bundle.cmd --no-installers
rem Options are listed at the top of scripts\make-offline-bundle.R.
setlocal
set "RS="
for /d %%D in ("%ProgramFiles%\R\R-4.6.*") do call :check "%%D"
if not defined RS where Rscript >nul 2>nul && set "RS=Rscript"
if not defined RS goto noR
cd /d "%~dp0"
if "%~1"=="" goto askrun
"%RS%" scripts\make-offline-bundle.R %*
goto end
:askrun
"%RS%" scripts\make-offline-bundle.R --ask-stick
goto end
:noR
echo R 4.6 was not found. Install it from https://cloud.r-project.org/ and run this again.
goto end
:check
echo %~nx1| findstr /r /c:"^R-4\.6\.[0-9][0-9]*$" >nul || goto :eof
if exist "%~1\bin\Rscript.exe" set "RS=%~1\bin\Rscript.exe"
goto :eof
:end
echo.
pause
