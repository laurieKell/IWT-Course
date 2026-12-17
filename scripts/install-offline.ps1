# IWT course: install everything from the USB stick, no internet needed.
#
# This is the PowerShell alternative to scripts/install-offline.R (the main
# route, started by INSTALL.cmd). It does the same and installs R itself, so it
# needs no R beforehand. Start it with INSTALL-powershell.cmd on the stick.
#
# Run it by double-clicking INSTALL.cmd in the root of the stick, or:
#   powershell -ExecutionPolicy Bypass -File scripts\install-offline.ps1
#
# It does, in order (steps already done are skipped, so it is safe to re-run):
#   1. installs R 4.6.x, Rtools45 and RStudio from <stick>\installers
#      (asks for administrator rights once, for this step only)
#   2. copies the course folder to C:\IWT-Course
#   3. installs the course R packages from the bundled offline repo
#
# Options:  -Dest C:\IWT-Course   where the course is copied
#           -DryRun               show what would happen, change nothing
#           -SkipPackages         stop after the software and the copy
param(
  [string]$Dest = "C:\IWT-Course",
  [ValidateSet("All", "Software")][string]$Phase = "All",
  [switch]$DryRun,
  [switch]$SkipPackages
)

$ErrorActionPreference = "Stop"
$course = Split-Path -Parent $PSScriptRoot          # ...\IWT-Course
$stick  = Split-Path -Parent $course                # stick root
$inst   = Join-Path $stick "installers"

function Say($m) { Write-Host $m }
function IsAdmin {
  ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
  ).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}
function FindRscript {
  $d = Join-Path $env:ProgramFiles "R"
  if (-not (Test-Path $d)) { return $null }
  Get-ChildItem $d -Directory | Where-Object { $_.Name -match '^R-4\.6\.\d+$' } |
    Sort-Object Name -Descending |
    ForEach-Object { Join-Path $_.FullName "bin\Rscript.exe" } |
    Where-Object { Test-Path $_ } | Select-Object -First 1
}
function FindInstaller($pattern) {
  if (-not (Test-Path $inst)) { return $null }
  Get-ChildItem $inst -Filter $pattern | Sort-Object Name -Descending | Select-Object -First 1
}
function RunInstaller($file, $args_, $label) {
  Say "Installing $label ($($file.Name)) ..."
  if ($DryRun) { Say "  [dry run] $($file.FullName) $args_"; return }
  $p = Start-Process -FilePath $file.FullName -ArgumentList $args_ -Wait -PassThru
  if ($p.ExitCode -ne 0) { throw "$label installer failed, exit code $($p.ExitCode)." }
}

# --- 1. software ---------------------------------------------------------
$needR  = -not (FindRscript)
$needRt = -not (Test-Path "C:\rtools45\usr\bin\make.exe")
$rsExe  = @("$env:ProgramFiles\RStudio\rstudio.exe",
            "$env:ProgramFiles\RStudio\bin\rstudio.exe",
            "$env:LOCALAPPDATA\Programs\RStudio\rstudio.exe") |
          Where-Object { Test-Path $_ } | Select-Object -First 1
$needRs = -not $rsExe
$fR  = FindInstaller "R-4.6.*-win.exe"
$fRt = FindInstaller "rtools45-*.exe" | Where-Object { $_ -and $_.Name -notlike "*aarch64*" }
$fRs = FindInstaller "RStudio-*.exe"

if ($Phase -eq "Software" -or $Phase -eq "All") {
  $todo = @()
  if ($needR)  { if ($fR)  { $todo += "R" }       else { Say "WARNING: R is missing and no R-4.6.*-win.exe in $inst" } }
  if ($needRt) { if ($fRt) { $todo += "Rtools" }  else { Say "WARNING: Rtools45 installer not in $inst (only needed for source packages)" } }
  if ($needRs) { if ($fRs) { $todo += "RStudio" } else { Say "WARNING: RStudio is missing and no installer in $inst" } }

  if ($todo.Count -gt 0 -and -not (IsAdmin) -and -not $DryRun) {
    Say "Administrator rights are needed to install: $($todo -join ', '). Asking once ..."
    $a = "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`" -Phase Software -Dest `"$Dest`""
    $p = Start-Process powershell -ArgumentList $a -Verb RunAs -Wait -PassThru
    if ($p.ExitCode -ne 0) { throw "The software step failed (exit code $($p.ExitCode))." }
  } else {
    if ($needR -and $fR) {
      RunInstaller $fR "/VERYSILENT /SUPPRESSMSGBOXES /NORESTART" "R"
    }
    if ($needRt -and $fRt) {
      RunInstaller $fRt "/VERYSILENT /SUPPRESSMSGBOXES /NORESTART" "Rtools45"
    }
    if ($needRs -and $fRs) {
      # RStudio is not needed for the packages, so a failure here only warns.
      # If the silent install fails, open the normal installer wizard instead.
      try { RunInstaller $fRs "/S" "RStudio" }
      catch {
        Say "WARNING: $($_.Exception.Message)"
        Say "  Opening the RStudio installer window; click through it, then this script continues."
        try { Start-Process -FilePath $fRs.FullName -Wait }
        catch { Say "  Could not start it either. Install RStudio by hand from $($fRs.FullName); continuing." }
      }
    }
    if (-not $todo) { Say "R, Rtools and RStudio are already installed." }
  }
}
if ($Phase -eq "Software") { exit 0 }

# --- 2. copy the course --------------------------------------------------
Say "Copying the course to $Dest ..."
if ($DryRun) {
  Say "  [dry run] robocopy `"$course`" `"$Dest`" /E /XO"
} else {
  # /XO keeps files you changed in $Dest if they are newer than the stick's.
  robocopy $course $Dest /E /XO /NFL /NDL /NJH /NJS /NP | Out-Null
  if ($LASTEXITCODE -ge 8) { throw "robocopy failed (exit code $LASTEXITCODE)." }
}

# --- 3. packages ---------------------------------------------------------
if ($SkipPackages) { Say "Skipping packages (-SkipPackages)."; exit 0 }
$rs = FindRscript
if (-not $rs) {
  if ($DryRun) { Say "  [dry run] R 4.6 is not installed yet; the package step would run Rscript from it."; exit 0 }
  throw "R 4.6 was not found under $env:ProgramFiles\R. Install it from $inst and re-run."
}
Say "Installing the course packages with $rs ..."
if ($DryRun) { Say "  [dry run] Rscript: setwd('$Dest'); source('scripts/pkgs.R')"; exit 0 }

# Make sure the personal library exists so the install is not interactive.
& $rs -e "dir.create(Sys.getenv('R_LIBS_USER'), recursive = TRUE, showWarnings = FALSE)"
$code = "setwd('" + ($Dest -replace '\\', '/') + "'); source('scripts/pkgs.R')"
& $rs -e $code
if ($LASTEXITCODE -ne 0) { throw "scripts/pkgs.R failed (exit code $LASTEXITCODE)." }

Say ""
Say "Done. Open $Dest\IWT-Course.Rproj in RStudio, then knit the notebooks in Rmd/"
Say "or run: source(`"scripts/knit-all.R`")"
