# Offline package bundle (Windows, no internet)

Use this when the classroom PC has **no internet**. The offline zip holds every R package the notebooks need as Windows binaries for **R 4.6**. `scripts/pkgs.R` detects the unzipped folder and installs from disk only.

macOS and Linux are not supported by this bundle.

## What you need on the offline PC

1. **R 4.6** (not 4.5 or 4.7). Check with `R.version.string` in the R console.
2. **RStudio** (recommended). Pandoc for knitting HTML comes with RStudio.
3. The **IWT-Course** folder (clone, zip download, or USB copy of the repository).
4. The offline zip: **`iwt-offline-win-r4.6.zip`**  
   Download it beforehand from the [v1.0-offline release](https://github.com/laurieKell/IWT-Course/releases/tag/v1.0-offline), or copy it from a USB stick.

You do **not** need Rtools for the offline install.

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
- installs FishLife from `offline/src/contrib/FishLife_3.1.0.tar.gz` (pure R source; no compiler)
- makes **no** download calls

The small `bin/windows/contrib/4.6/` tree shipped **inside the git repo** is only the six course packages used for an *online* Windows install. The full offline zip is much larger and lives under `offline/` after you unzip it. Do not confuse the two.

## Copying the whole course to USB

On a machine with internet:

1. Get the repository (clone or download ZIP).
2. Download `iwt-offline-win-r4.6.zip`.
3. Optionally unzip it into the course folder already, so the USB stick has `offline/` ready.
4. Copy the whole `IWT-Course` folder (with `offline/` if already unzipped) to the stick.
5. On the offline PC, copy the folder to disk, open the `.Rproj`, run `source("scripts/pkgs.R")`.

You can also keep the zip zipped on the stick and unzip on the offline PC (step 2 above).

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
