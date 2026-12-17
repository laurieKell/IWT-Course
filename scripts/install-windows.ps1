<#
.SYNOPSIS
  Set up the IWT-Course on Windows: R 4.6, RStudio, the course files and
  every R package the notebooks load.

.DESCRIPTION
  Steps, each skipped if already done:
    1. Install R 4.6 from R-4.6.*-win.exe in the source folder.
    2. Install RStudio from RStudio-*.exe in the source folder.
    3. Unzip the course (IWT-Course-*.zip) to the destination folder,
       unless the script is already running inside a course folder.
    4. Unzip iwt-offline-win-r4.6.zip into the course folder, so that
       offline/ exists and scripts/pkgs.R installs with no internet.
    5. Run scripts/pkgs.R with Rscript.

  With -Online, step 4 is skipped and packages come from the internet.
  If an installer is missing and -Online is set, it is downloaded.

.PARAMETER Source
  Folder holding the installers and zips. Default: the folder this script
  is in (for example the USB stick).

.PARAMETER Dest
  Where to put the course. Default: Documents\IWT-Course.

.PARAMETER Online
  Install packages from the internet instead of the offline bundle.

.PARAMETER SkipRStudio
  Do not install RStudio.

.PARAMETER DryRun
  Report what would be done, without installing or copying anything.

.EXAMPLE
  .\install-windows.ps1
  .\install-windows.ps1 -Online
  .\install-windows.ps1 -Dest C:\work\IWT-Course -DryRun
#>
[CmdletBinding()]
param(
  [string]$Source = '',
  [string]$Dest = (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'IWT-Course'),
  [switch]$Online,
  [switch]$SkipRStudio,
  [switch]$DryRun
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$RVersion = '4.6.2'

function Step($msg) { Write-Host "`n== $msg" -ForegroundColor Cyan }
function Info($msg) { Write-Host "   $msg" }
function Done($msg) { Write-Host "   $msg" -ForegroundColor Green }
function Fail($msg) { Write-Host "   $msg" -ForegroundColor Red; exit 1 }

function Find-One($pattern) {
  Get-ChildItem -Path $Source -Filter $pattern -File -ErrorAction SilentlyContinue |
    Sort-Object Name -Descending | Select-Object -First 1
}

function Find-Rscript {
  $roots = @("$env:ProgramFiles\R", "$env:LOCALAPPDATA\Programs\R")
  foreach ($key in 'HKLM:\SOFTWARE\R-core\R', 'HKCU:\SOFTWARE\R-core\R') {
    $p = (Get-ItemProperty $key -ErrorAction SilentlyContinue).InstallPath
    if ($p) { $roots += (Split-Path $p -Parent) }
  }
  foreach ($r in ($roots | Select-Object -Unique)) {
    $hit = Get-ChildItem -Path $r -Directory -Filter 'R-4.6.*' -ErrorAction SilentlyContinue |
      Sort-Object Name -Descending | Select-Object -First 1
    if ($hit) {
      $exe = Join-Path $hit.FullName 'bin\Rscript.exe'
      if (Test-Path $exe -ErrorAction SilentlyContinue) { return $exe }
    }
  }
  return $null
}

function Find-RStudio {
  foreach ($p in "$env:ProgramFiles\RStudio\rstudio.exe",
                 "$env:LOCALAPPDATA\Programs\RStudio\rstudio.exe") {
    if (Test-Path $p -ErrorAction SilentlyContinue) { return $p }
  }
  return $null
}

function Get-File($url, $out) {
  Info "Downloading $url"
  if (-not $DryRun) { curl.exe -fsSL --retry 3 -o $out $url; if ($LASTEXITCODE) { Fail "Download failed: $url" } }
}

function Unzip($zip, $to) {
  Add-Type -AssemblyName System.IO.Compression.FileSystem
  [IO.Compression.ZipFile]::ExtractToDirectory($zip, $to)
}

if (-not $Source) { $Source = $PSScriptRoot }
$Source = (Resolve-Path $Source).Path
Write-Host "IWT-Course setup" -ForegroundColor Cyan
Info "Source folder : $Source"
Info "Packages from : $(if ($Online) {'internet'} else {'offline bundle'})"
if ($DryRun) { Info "Dry run: nothing will be installed or copied." }

# --- 1. R 4.6 --------------------------------------------------------------
Step "R 4.6"
$rscript = Find-Rscript
if ($rscript) {
  Done "Found $rscript"
} else {
  $inst = Find-One 'R-4.6.*-win.exe'
  if (-not $inst) {
    if (-not $Online) { Fail "R 4.6 is not installed and R-4.6.*-win.exe is not in $Source." }
    $file = Join-Path $env:TEMP "R-$RVersion-win.exe"
    Get-File "https://cran.r-project.org/bin/windows/base/R-$RVersion-win.exe" $file
    $inst = Get-Item $file -ErrorAction SilentlyContinue
  }
  Info "Installing $($inst.Name) (Windows may ask for permission)"
  if (-not $DryRun) {
    $p = Start-Process $inst.FullName -ArgumentList '/VERYSILENT','/SUPPRESSMSGBOXES','/NORESTART' -Wait -PassThru
    if ($p.ExitCode) { Fail "R installer exited with code $($p.ExitCode)." }
    $rscript = Find-Rscript
    if (-not $rscript) { Fail "R installed but Rscript.exe for R 4.6 was not found." }
    Done "Installed $rscript"
  }
}

# --- 2. RStudio ------------------------------------------------------------
Step "RStudio"
if ($SkipRStudio) {
  Info "Skipped (-SkipRStudio)."
} elseif (Find-RStudio) {
  Done "Found $(Find-RStudio)"
} else {
  $inst = Find-One 'RStudio-*.exe'
  if (-not $inst -and $Online) {
    $file = Join-Path $env:TEMP 'RStudio-latest.exe'
    Get-File 'https://rstudio.org/download/latest/stable/desktop/windows/RStudio-latest.exe' $file
    $inst = Get-Item $file -ErrorAction SilentlyContinue
  }
  if (-not $inst) {
    Info "RStudio-*.exe not found in $Source; skipping. The course still runs from R."
  } else {
    Info "Installing $($inst.Name) (Windows may ask for permission)"
    if (-not $DryRun) {
      $p = Start-Process $inst.FullName -ArgumentList '/S' -Wait -PassThru
      if ($p.ExitCode) { Fail "RStudio installer exited with code $($p.ExitCode)." }
      Done "Installed RStudio"
    }
  }
}

# --- 3. Course files -------------------------------------------------------
Step "Course files"
$here = Split-Path $PSScriptRoot -Parent
if (Test-Path (Join-Path $here 'IWT-Course.Rproj')) {
  $course = $here
  Done "Using the course folder this script is in: $course"
} elseif (Test-Path (Join-Path $Dest 'IWT-Course.Rproj')) {
  $course = $Dest
  Done "Already unzipped: $course"
} else {
  $zip = Find-One 'IWT-Course*.zip'
  if (-not $zip) { Fail "No IWT-Course*.zip in $Source, and no course at $Dest." }
  $course = $Dest
  Info "Unzipping $($zip.Name) to $Dest"
  if (-not $DryRun) {
    $tmp = Join-Path $env:TEMP ("iwt-" + [guid]::NewGuid())
    Unzip $zip.FullName $tmp
    $inner = Get-ChildItem $tmp -Directory | Select-Object -First 1
    New-Item -ItemType Directory -Force (Split-Path $Dest -Parent) | Out-Null
    Move-Item $inner.FullName $Dest
    Remove-Item $tmp -Recurse -Force
    Done "Course is in $Dest"
  }
}

# --- 4. Offline package bundle ----------------------------------------------
Step "Offline package bundle"
$offIndex = Join-Path $course 'offline\bin\windows\contrib\4.6\PACKAGES'
if ($Online) {
  Info "Skipped (-Online). Packages will come from the internet."
} elseif (Test-Path $offIndex) {
  Done "Already unpacked: $(Join-Path $course 'offline')"
} else {
  $bundle = Find-One 'iwt-offline-win-r4.6.zip'
  if (-not $bundle) { Fail "iwt-offline-win-r4.6.zip is not in $Source. Copy it there, or rerun with -Online." }
  Info "Unpacking $($bundle.Name) into $course (about 400 MB)"
  if (-not $DryRun) {
    Unzip $bundle.FullName $course
    if (-not (Test-Path $offIndex)) { Fail "Bundle unpacked but $offIndex is missing." }
    Done "Unpacked to $(Join-Path $course 'offline')"
  }
}

# --- 5. R packages -----------------------------------------------------------
Step "R packages"
$pkgs = Join-Path $course 'scripts\pkgs.R'
if ($DryRun) {
  Info "Would run: Rscript `"$pkgs`""
  Write-Host "`nDry run finished." -ForegroundColor Cyan
  exit 0
}
if (-not (Test-Path $pkgs)) { Fail "$pkgs not found." }
Info "Running scripts\pkgs.R (this takes a few minutes)"
Push-Location $course
& $rscript $pkgs
$code = $LASTEXITCODE
Pop-Location
if ($code) { Fail "pkgs.R stopped with an error (exit code $code). See the messages above." }

Write-Host "`nSetup finished. Open $(Join-Path $course 'IWT-Course.Rproj') and knit Rmd\01_ss-out first." -ForegroundColor Green
