# Build the offline USB bundle and (optionally) copy it to a USB stick.
# PowerShell alternative to make-bundle.cmd, which runs scripts/make-offline-bundle.R
# directly (that R script can also copy to the stick: --stick=D: --eject).
# Start this one with make-bundle-powershell.cmd.
# Windows PowerShell 5.1 compatible. Needs internet (to download packages and
# installers) and R 4.6. Run it via make-bundle.cmd in the repo root, or:
#
#   powershell -ExecutionPolicy Bypass -File scripts\make-bundle.ps1 [options]
#
# Options:
#   -Out <dir>        where the bundle is built (default: IWT-USB next to the project)
#   -Stick <D:>       copy the finished bundle to <D:>\IWT-USB, flush it, check sizes
#   -Eject            eject the stick afterwards (only with -Stick)
#   -NoInstallers     leave out the R, Rtools and RStudio installers (small bundle)
#   -NoRStudio        leave out only the RStudio installer
#   -NoGit            copy the folder instead of using git to pick the course files
#   -ReleaseZip       also write iwt-offline-win-r4.6.zip for a GitHub release
#   -DryRun           show what would run, change nothing
#
# Without -Stick, it asks which removable drive to use, BEFORE the build starts
# (type s to skip the copy; r looks again after you plug the stick in).
param(
  [string]$Out = "",
  [string]$Stick = "",
  [switch]$Eject,
  [switch]$NoInstallers,
  [switch]$NoRStudio,
  [switch]$NoGit,
  [switch]$ReleaseZip,
  [switch]$DryRun
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
if (-not $Out) { $Out = Join-Path (Split-Path -Parent $root) "IWT-USB" }

function Say($m) { Write-Host $m }

# --- 1. find Rscript for R 4.6 --------------------------------------------
function FindRscript {
  $cands = @()
  $onPath = Get-Command Rscript.exe -ErrorAction SilentlyContinue
  if ($onPath) { $cands += $onPath.Source }
  foreach ($base in @($env:ProgramFiles, "${env:ProgramFiles(x86)}", "$env:LOCALAPPDATA\Programs")) {
    if (-not $base) { continue }
    $d = Join-Path $base "R"
    if (Test-Path $d) {
      $cands += Get-ChildItem $d -Directory |
        Where-Object { $_.Name -match '^R-4\.6\.\d+$' } |
        Sort-Object Name -Descending |
        ForEach-Object { Join-Path $_.FullName "bin\Rscript.exe" }
    }
  }
  foreach ($c in $cands) {
    if (-not (Test-Path $c)) { continue }
    $v = & $c --version 2>&1 | Out-String
    if ($v -match "version 4\.6\.") { return $c }
  }
  return $null
}
$rs = FindRscript
if (-not $rs) {
  throw "R 4.6 was not found. Install R 4.6 from https://cloud.r-project.org/ and run this again."
}
Say "Using R: $rs"

# --- 2. which stick? Asked first, so the build can then run unattended -------
# Drive letters differ from PC to PC. Unless -Stick is given, list the removable
# drives and ask; only "s" skips the copy, a stray Enter just asks again.
if (-not $Stick -and -not $DryRun) {
  while ($true) {
    $vols = @(Get-Volume | Where-Object { $_.DriveLetter -and $_.DriveType -eq "Removable" })
    Say ""
    if ($vols.Count -gt 0) {
      Say "Removable drives:"
      $vols | ForEach-Object {
        Say ("  {0}:  {1}  {2:N1} GB free" -f $_.DriveLetter, $_.FileSystemLabel, ($_.SizeRemaining / 1GB))
      }
      $msg = "Copy the bundle to which drive? (letter, r = look again, s = skip the copy)"
    } else {
      Say "No removable drive found."
      $msg = "Plug the stick in, then type r (look again) or s (skip the copy)"
    }
    do {
      try { $ans = (Read-Host $msg).Trim() } catch { $ans = "s" }   # no console: skip
    } while ($ans -eq "")
    if ($ans -eq "r") { continue }
    if ($ans -ne "s") { $Stick = $ans }
    break
  }
}
if ($Stick -and -not $DryRun) {                # fail now, not after a long build
  $l = $Stick.Trim().TrimEnd(":", "\").ToUpper()
  if ($l.Length -ne 1) { throw "Give a single drive letter, for example -Stick D:" }
  if (-not (Test-Path "${l}:\")) { throw "Drive ${l}: was not found." }
  if ((Get-Volume -DriveLetter $l).DriveType -ne "Removable") {
    throw "Drive ${l}: is not a removable drive; refusing to copy there."
  }
  $Stick = $l
  Say "The bundle will be copied to ${l}:\IWT-USB when the build is done."
}

# --- 3. build --------------------------------------------------------------
$flags = @("--no-stick")                      # the copy is done below, by this script
if ($NoInstallers) { $flags += "--no-installers" }
if ($NoRStudio)    { $flags += "--no-rstudio" }
if ($NoGit)        { $flags += "--no-git" }
if ($ReleaseZip)   { $flags += "--release-zip" }
$script = Join-Path $root "scripts\make-offline-bundle.R"
$rargs = @($script, $Out) + $flags
Say "Building the bundle in $Out (several minutes; needs internet the first time) ..."
if ($DryRun) {
  Say "  [dry run] $rs $($rargs -join ' ')"
} else {
  Push-Location $root
  try {
    & $rs @rargs
    if ($LASTEXITCODE -ne 0) { throw "The bundle build failed (exit code $LASTEXITCODE)." }
  } finally { Pop-Location }
}

# --- 4. copy to a USB stick (optional) --------------------------------------
if ($Stick) {
  $letter = $Stick.Trim().TrimEnd(":", "\").ToUpper()
  if ($letter.Length -ne 1) { throw "Give a single drive letter, for example -Stick D:" }
  $drive = "${letter}:\"
  $dest = "${letter}:\IWT-USB"
  if ($DryRun) {
    Say "  [dry run] robocopy `"$Out`" `"$dest`" /E, then flush $letter and compare sizes"
  } else {
    if (-not (Test-Path $drive)) { throw "Drive $drive was not found." }
    $vol = Get-Volume -DriveLetter $letter
    if ($vol.DriveType -ne "Removable") {
      throw "Drive $drive is not a removable drive; refusing to copy there."
    }
    Say "Copying to $dest (adds and updates files, deletes nothing) ..."
    robocopy $Out $dest /E /NFL /NDL /NP /R:2 /W:2 | Out-Null
    if ($LASTEXITCODE -ge 8) { throw "robocopy failed (exit code $LASTEXITCODE)." }
    Say "Flushing the write cache ..."
    Write-VolumeCache -DriveLetter $letter

    # Compare names and sizes of every bundle file.
    $src = (Resolve-Path $Out).Path
    $map = @{}
    Get-ChildItem $dest -Recurse | Where-Object { -not $_.PSIsContainer } |
      ForEach-Object { $map[$_.FullName.Substring($dest.Length + 1)] = $_.Length }
    $bad = 0
    Get-ChildItem $src -Recurse | Where-Object { -not $_.PSIsContainer } | ForEach-Object {
      $rel = $_.FullName.Substring($src.Length + 1)
      if ($rel -like "iwt-offline-win-r4.6.zip") { return }
      if (-not $map.ContainsKey($rel) -or $map[$rel] -ne $_.Length) { $bad++; Say "  MISSING OR DIFFERENT: $rel" }
    }
    if ($bad -gt 0) { throw "$bad file(s) on the stick do not match. Run this again; if it repeats, the stick may be faulty." }
    Say "Copy verified: every file is on the stick with the right size."

    if ($Eject) {
      Say "Ejecting drive $letter ..."
      $sh = New-Object -ComObject Shell.Application
      $sh.Namespace(17).ParseName("${letter}:").InvokeVerb("Eject")
      Say "Wait for Windows to say it is safe to remove, then unplug the stick."
    } else {
      Say "Eject the stick with 'Safely Remove Hardware' before unplugging it."
    }
  }
}

Say ""
if ($NoInstallers) {
  Say "Done. Copy the IWT-Course folder to the offline PC, open IWT-Course.Rproj and run source(`"scripts/pkgs.R`")."
} else {
  Say "Done. On the offline PC, double-click INSTALL.cmd from the IWT-USB folder."
}
