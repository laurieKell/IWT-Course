# Offline package bundle (Windows, no internet)

Use this when the classroom PC has **no internet**. The offline zip holds every R package the notebooks need as Windows binaries for **R 4.6**. `scripts/pkgs.R` detects the unzipped folder and installs from disk only.

macOS and Linux are not supported by this bundle.

## What you need on the offline PC

1. **R 4.6** (not 4.5 or 4.7). Check with `R.version.string` in the R console.
2. **RStudio** (recommended). Pandoc for knitting HTML comes with RStudio.
3. The **IWT-Course** folder (clone, zip download, or USB copy of the repository).
4. The offline zip: **`iwt-offline-win-r4.6.zip`**  
   Download it beforehand from the [v1.0-offline release](https://github.com/laurieKell/IWT-Course/releases/tag/v1.0-offline), or copy it from a USB stick.

You do **not** need Rtools for the offline install. (The USB bundle still ships the Rtools installer, so the laptop is complete; see "Building the USB bundle".)

## One-time setup

Do this once per PC (or once per R library).

### 1. Put the course folder where you will work

Example:

```text
C:\IWT-Course\
  IWT-Course.Rproj
  Rmd\
  data\
  scripts\
  ...
```

Open `IWT-Course.Rproj` in RStudio so the working directory is the project root.

### 2. Unzip the bundle **inside** that folder

Unzip so you get an `offline` directory **next to** `scripts` and `Rmd`, not a nested extra folder:

```text
C:\IWT-Course\
  offline\
    bin\windows\contrib\4.6\PACKAGES
    bin\windows\contrib\4.6\*.zip
    src\contrib\FishLife_3.1.0.tar.gz
  scripts\pkgs.R
  Rmd\
  ...
```

**Check:** this file must exist:

```text
offline\bin\windows\contrib\4.6\PACKAGES
```

If you instead see `IWT-Course\iwt-offline-win-r4.6\offline\...`, move the inner `offline` folder up one level (or unzip again with the right target).

### 3. Install packages from the bundle

In the RStudio console (project root):

```r
source("scripts/pkgs.R")
```

You should see a line like `Offline install from .../offline`, then:

```text
All course packages are installed (offline).
```

If the message says only `All course packages are installed.` (no “offline”), the script did **not** find the bundle and may try the internet. Stop and fix the folder layout.

### 4. Knit a notebook

Open any file under `Rmd/` and knit it, or knit everything:

```r
source("scripts/knit-all.R")
```

Knit from `Rmd/` (or use the project as above). Paths such as `../data` resolve from that folder.

## What the script does offline

When `offline/bin/windows/contrib/4.6/PACKAGES` is present on Windows with R 4.6, `pkgs.R`:

- sets the package repo to that local `offline/` tree (`file:///` only)
- installs the course packages as binaries from `offline/bin/windows/contrib/4.6/`
- installs FishLife from the bundle (a binary, or `offline/src/contrib/FishLife_3.1.0.tar.gz` in older bundles; pure R, no compiler)
- makes **no** download calls

The small `bin/windows/contrib/4.6/` tree shipped **inside the git repo** is only the six course packages used for an *online* Windows install. The full offline zip is much larger and lives under `offline/` after you unzip it. Do not confuse the two.

## Building the USB bundle (instructor)

**Quick way:** double-click `make-bundle.cmd` in the repo root. It finds R 4.6, builds the bundle, then lists your removable drives and offers to copy the bundle to one (it adds and updates files and deletes nothing, flushes the stick and checks every file size). Options, from a terminal:

```powershell
.\make-bundle.cmd --stick=D: --eject    # build, copy to D:\IWT-USB, then eject D:
.\make-bundle.cmd --no-installers       # small bundle, no R/Rtools/RStudio installers
```

`make-bundle.cmd` only locates R and runs `scripts/make-offline-bundle.R`, which is plain R and does all the work (build, stick copy, flush, check, eject). The full option list is at the top of that file. The rest of this section describes what the builder does and how to call it directly.

Run this once, on a Windows PC **with internet** and R 4.6. RStudio and Rtools are fine; nothing else is needed (git is optional). The script also downloads the R, Rtools and RStudio installers (about 950 MB).

### On a fresh laptop (only R, RStudio, Rtools)

1. Get the course folder without git: on the GitHub page choose **Code, Download ZIP**, then unzip it (for example to `C:\IWT-Course`). With git, clone it instead.
2. Open `IWT-Course.Rproj` in RStudio.
3. In the console run:

   ```r
   source("scripts/make-offline-bundle.R")
   ```

   The script first installs the course packages from the internet (`scripts/pkgs.R`, a few minutes), then zips them. Rtools is only used if a package has to be built from source; the course packages come as Windows binaries, so it normally is not needed.
4. When it ends with "Done", copy the contents of `IWT-USB` (created next to the project folder) to the stick.

Use `Rscript scripts/make-offline-bundle.R` from a terminal if you prefer.

### On a PC where the course already works

Skip step 3's install: the script sees the packages are there and makes no internet calls.

```powershell
Rscript scripts/make-offline-bundle.R
```

It writes `IWT-USB` next to the project folder (or pass another folder as the first argument):

```text
IWT-USB\
  START-HERE.txt
  INSTALL.cmd            double-click on the offline PC
  installers\            R 4.6.2, Rtools45, RStudio (about 950 MB, downloaded once, reused)
  IWT-Course\            course files, plus offline\ already in place
```

- With git, the course files are the **tracked** files as they are now, including uncommitted edits to tracked files. Untracked files are listed as a warning and left out (`git add` them first). Without git (or with `--no-git`) the project folder is copied minus generated and ignored files.
- The packages are zipped from the library on the build PC (about 185 packages, roughly 400 MB), so the stick gets the versions you tested. `offline/MANIFEST.csv` lists them.
- Add `--release-zip` to also write `iwt-offline-win-r4.6.zip` (the `offline/` folder alone) for the GitHub release.

Copy the **contents of `IWT-USB`** to the stick (about 1.4 GB, so use a stick with at least 2 GB free). Flags:

- `--no-installers`: leave out the installers (the bundle is then about 480 MB; copy only `IWT-Course`). Use this when the target PCs already have R 4.6, Rtools and RStudio.
- `--no-rstudio`: leave out only RStudio.
- `--stick=D:`: after building, copy to `D:\IWT-USB` (adds and updates files, deletes nothing, flushes the stick, checks every file size); add `--eject` to eject it. `--ask-stick` lists removable drives and asks (what a double-click of `make-bundle.cmd` does).

### On the offline PC (nothing installed yet)

1. Double-click **`INSTALL.cmd`** on the stick and accept the administrator prompts (one to install R, one to install Rtools and RStudio; only on a PC that has none of them).
2. `INSTALL.cmd` installs R 4.6.2 if it is missing (the one step that cannot be an R script), then runs `IWT-Course\scripts\install-offline.R`. That script installs Rtools45 and RStudio from `installers\` (anything already installed is skipped; if the silent RStudio install fails, the normal installer window opens), copies `IWT-Course` to `C:\IWT-Course`, and installs the course packages from `offline\`. It ends with "Done".
3. Open `C:\IWT-Course\IWT-Course.Rproj` in RStudio and knit the notebooks.

It is safe to run again. With R 4.6 installed you can also run the R script directly: `Rscript IWT-Course\scripts\install-offline.R --dry-run` prints the steps and changes nothing. Other options: `--dest=D:/IWT` copies the course somewhere else, `--skip-packages` stops after the copy. RStudio is included because knitting needs its pandoc.

### PowerShell alternative

If you prefer PowerShell, or `INSTALL.cmd` does not suit a PC, the same two jobs exist as PowerShell scripts:

- On the stick, double-click **`INSTALL-powershell.cmd`** (runs `IWT-Course\scripts\install-offline.ps1`). It does everything `INSTALL.cmd` does, including installing R itself, so it needs no R beforehand. Options: `-DryRun`, `-Dest D:\IWT`, `-SkipPackages`.
- To build the bundle, double-click **`make-bundle-powershell.cmd`** in the repo root (runs `scripts/make-bundle.ps1`). Options: `-Stick D:`, `-Eject`, `-NoInstallers`, `-NoRStudio`, `-NoGit`, `-ReleaseZip`, `-DryRun`.

Both routes give the same bundle and the same installed result; the R scripts are the main ones and the PowerShell ones are kept as a fallback.

Without the scripts: run the three installers by hand, copy `IWT-Course` to disk, open `IWT-Course.Rproj` and run `source("scripts/pkgs.R")`. You do not need to unzip anything, because `offline/` is already in place.

You can still use the GitHub release zip instead: unzip `iwt-offline-win-r4.6.zip` inside a normal clone, as in the setup steps above.

R may warn that some packages were built under a slightly different R 4.6.x. That is harmless.

## Troubleshooting

| Symptom | Likely cause | What to do |
|:---|:---|:---|
| `The offline bundle is for R 4.6; this is R …` | Wrong R version | Install R 4.6, or remove `offline/` and use internet install |
| Install tries CRAN / r-universe URLs | `offline/.../PACKAGES` not found | Fix unzip path so `offline/bin/windows/contrib/4.6/PACKAGES` exists |
| Nested folder `...\iwt-offline-win-r4.6\offline\...` | Zip extracted as an extra directory | Move `offline` up into the project root |
| Some packages missing after install | Incomplete zip or interrupted copy | Re-copy the zip, unzip again, re-run `pkgs.R` |
| Knit fails on pandoc | RStudio / pandoc missing | Install RStudio (includes pandoc) |
| Notebook cannot find `../data` or `../om` | Wrong working directory | Open `IWT-Course.Rproj`; knit from `Rmd/` |

To force an online install on a Windows machine that still has an `offline/` folder, temporarily rename or remove `offline/`, then run `source("scripts/pkgs.R")` again.

## Limits

- **Windows + R 4.6 only.**
- Prepared for the package set this course installs; it is not a general CRAN mirror.
- After a successful offline install you can delete `offline/` to save disk space; the packages stay in your R library. Keep the zip (or USB copy) if you may need to reinstall later.
