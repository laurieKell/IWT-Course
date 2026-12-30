# Offline bundle (Windows, no internet)

For the course team. Attendees: see [Install the course](install.md).

For classroom or "burner" PCs with **no internet**. You build one bundle on a PC that has internet, copy it to a USB stick, and install from the stick on the offline PC. The bundle holds the installers for R 4.6.2, Rtools45 and RStudio, the course files, and every R package the notebooks need (about 185, as Windows binaries).

Windows only. macOS and Linux are not supported.

| | Part 1: create the bundle | Part 2: install on the offline PC |
|:---|:---|:---|
| Where | Any Windows PC **with internet** and R 4.6 | Any Windows PC, **no internet needed**, nothing pre-installed |
| Run | `scripts/make-bundle.cmd` | `INSTALL.cmd` from the stick |
| Time | 5 to 10 min (plus about 950 MB of downloads the first time) | 10 to 25 min (Rtools is the slow part) |
| Needs | about 3 GB free disk, a stick with 2 GB free | administrator rights, about 8 GB free disk |

---

## Part 1. Create the bundle

**You need:** a Windows PC with internet, R 4.6 (RStudio and Rtools may be installed; git is optional), and a USB stick with at least 2 GB free.

1. **Get the repo.** Clone it, or on GitHub choose **Code, Download ZIP** and unzip it.
2. **Double-click `scripts/make-bundle.cmd`**. (From a terminal: `Rscript scripts/make-offline-bundle.R`. In RStudio with `IWT-Course.Rproj` open: `source("scripts/make-offline-bundle.R")`.)
   - If the course packages are not installed on this PC yet, it installs them first from the internet (`scripts/pkgs.R`, a few minutes).
   - It then zips the packages, downloads the R, Rtools and RStudio installers (reused on later runs), and writes everything to an `IWT-USB` folder next to the repo.
3. **Choose the stick.** The drive letter differs from PC to PC, so **at the start** it lists the removable drives and asks "Copy the bundle to which drive?". Plug the stick in first, then type its letter, for example `D` (type `r` to look again after plugging it in). It refuses fixed drives and unknown letters straight away, so a typo does not cost you a build. When the build is done it copies to `D:\IWT-USB` (it adds and updates files and deletes nothing), flushes the stick and checks every file size. Type `s` to skip the copy and copy the **contents** of `IWT-USB` yourself.
4. **Eject the stick safely** ("Safely Remove Hardware") before unplugging it. Pulling it out early can corrupt the stick.

Options, from a terminal in the repo root:

```powershell
.\scripts\make-bundle.cmd --stick=D: --eject    # no question: build, copy to D:\IWT-USB, flush, check, eject
.\scripts\make-bundle.cmd --no-stick            # no question, no copy (unattended build)
.\scripts\make-bundle.cmd --no-installers       # small bundle (about 480 MB), no R/Rtools/RStudio installers
.\scripts\make-bundle.cmd --no-rstudio          # leave out only RStudio
.\scripts\make-bundle.cmd --no-git              # copy the folder instead of using git to pick course files
.\scripts\make-bundle.cmd --release-zip         # also write iwt-offline-win-r4.6.zip for a GitHub release
```

`scripts/make-bundle.cmd` only locates R and runs `scripts/make-offline-bundle.R`, which does all the work. The option list is at the top of that file.

What you get (about 1.4 GB):

```text
IWT-USB\
  INSTALL.cmd             double-click on the offline PC
  START-HERE.txt          short instructions for whoever holds the stick
  installers\             R 4.6.2, Rtools45, RStudio, SHA256.txt
  IWT-Course\             the course files, plus offline\ (the package repo)
```

Notes:

- With git, the course files are the **tracked** files as they are now, including uncommitted edits to tracked files. Untracked files are listed as a warning and left out (`git add` them first).
- Packages are zipped from the library on the build PC, so the stick has the versions you tested. `IWT-Course\offline\MANIFEST.csv` lists them.
---

## Part 2. Install on the offline PC

**You need:** the stick, a Windows PC with administrator rights and about 8 GB free. No internet, no R, no RStudio, no Rtools needed beforehand.

1. **Plug in the stick** and open the `IWT-USB` folder.
2. **Double-click `INSTALL.cmd`** and accept the administrator prompts. On a PC with nothing installed there are two: one to install R, one to install Rtools and RStudio.
   - It first asks **where to put the course files**. Press Enter for the default `C:\IWT-Course` (on the C: drive), or type another folder such as `D:\IWT-Course`.
3. **Wait, and do not worry if the window looks blank or frozen.** The installers run silently, so the window can stay blank or show only lines such as `Installing: Rtools, RStudio ...` with no progress bar. The whole install takes 10 to 25 minutes; Rtools alone can take 5 to 15 minutes from a stick. Do not close the window. An RStudio installer window may pop up near the end; click through it. Task Manager shows the installer running, and `C:\rtools45` grows while Rtools installs.
4. **It ends with** `Done.` after the package step prints `All course packages are installed (offline).` The last lines tell you the folder the course files are in (by default `C:\IWT-Course`). Everything is skipped if already done, so you can run it again safely.
5. **Open `IWT-Course.Rproj` in that folder** (by default `C:\IWT-Course\IWT-Course.Rproj`) in RStudio. One command creates the data sets and renders everything:

   ```r
   source("scripts/run-all.R")
   ```

   It runs `run-ss3.R` (the North Atlantic results are included, so this is quick), `knit-all.R`, `run-iotc-fwd.R` (runs SS3 for the Indian Ocean forecasts), then renders the examples, the own-stock assessment and the slides. A failed step does not stop the others. Logs and `summary.csv` are in `run-all-log/`. To repeat one step from a terminal: `Rscript scripts/run-all.R slides`.

   The HTML goes to `Rmd/`. Equations are rendered by the browser itself (MathML), so they show without internet in Chrome or Edge 109 or later, Firefox and Safari.

6. **If you are testing the bundle**, use a PC that has never had R, and keep it offline from step 1 to the end. Then send back:
   - the `run-all-log` folder (`summary.csv` shows what passed and how long each step took);
   - `Rmd/knit-check/knit-summary.csv`;
   - a photo of the last lines of the `INSTALL.cmd` window, if it did not end with `Done.`

What `INSTALL.cmd` does: installs R 4.6.2 if it is missing (the one step that cannot be an R script), then runs `IWT-Course\scripts\install-offline.R`, which installs Rtools45 and RStudio (if the silent RStudio install fails, the normal installer window opens), copies the course to `C:\IWT-Course`, and installs the packages from `offline\` with no download calls. R may warn that a package was built under a slightly different R 4.6.x, and `haven` may mention `S7`. Both are harmless.

Options with R already installed:

```text
Rscript IWT-Course\scripts\install-offline.R --dry-run          show the steps, change nothing
Rscript IWT-Course\scripts\install-offline.R --dest=D:/IWT      copy the course somewhere else
Rscript IWT-Course\scripts\install-offline.R --skip-packages    stop after the copy
```

**By hand**, if `INSTALL.cmd` does not work: run the three installers in `installers\`, copy `IWT-Course` to `C:\IWT-Course`, open `IWT-Course.Rproj` and run `source("scripts/pkgs.R")` (it must end with "All course packages are installed (offline)").

---

## Troubleshooting

| Symptom | Likely cause | What to do |
|:---|:---|:---|
| Garbled file names, missing folders, `chkdsk` reports corruption | Stick was pulled out before Windows finished writing, or the stick is faulty | Format it (exFAT), run Part 1 step 3 again, then eject safely. If it repeats, use another stick |
| `INSTALL.cmd` says no R installer found | `installers\` was not copied | Copy the whole `IWT-USB` contents, including `installers\` |
| Window is blank, or shows `Installing ...`, for a long time | Silent installers show no progress; Rtools is slow | Wait; check Task Manager or `C:\rtools45` growing. If nothing runs for 10+ minutes, note the last line and re-run |
| RStudio silent install failed | Installer quirk on that PC | The normal installer window opens; click through it. Or run the RStudio file in `installers\` by hand |
| Install tries CRAN or r-universe URLs | `offline\bin\windows\contrib\4.6\PACKAGES` not found | Check that `C:\IWT-Course\offline\...` exists; use the full `IWT-Course` folder from the stick |
| `The offline bundle is for R 4.6; this is R ...` | Wrong R version | Install R 4.6 (`INSTALL.cmd` does this); R 4.5 or 4.7 will not work |
| Knit fails on pandoc | RStudio missing | Install RStudio from `installers\` (it carries pandoc) |
| Notebook cannot find `../data` or `../om` | Wrong working directory | Open `IWT-Course.Rproj`; knit from `Rmd/` |
| Equations show as raw `$...$` text | Very old browser | Use a current Chrome, Edge, Firefox or Safari |

To force an online install on a PC that still has an `offline/` folder, rename or remove `offline/` and run `source("scripts/pkgs.R")` again.

---

## Reference: the offline package repo

`scripts/pkgs.R` goes offline when `offline/bin/windows/contrib/4.6/PACKAGES` exists on Windows with R 4.6. It then sets the repo to that local `offline/` tree (`file:///` only), installs every course package as a binary from `offline/bin/windows/contrib/4.6/`, installs FishLife from the bundle (a binary; older bundles had `offline/src/contrib/FishLife_3.1.0.tar.gz`) and makes **no** download calls. Without `offline/` it installs from the internet as usual.

Each package zip in `offline/` carries a freshly generated `MD5` file, so installing from it gives no "wrong MD5 checksums" warnings.

The small `bin/windows/contrib/4.6/` tree inside the git repo is only the six course packages used for an *online* Windows install. It is not the offline bundle.

### Older method: the GitHub release zip

Without the USB bundle you can still use `iwt-offline-win-r4.6.zip` (the `offline/` folder alone) from the [v1.0-offline release](https://github.com/laurieKell/IWT-Course/releases/tag/v1.0-offline), or build it with `--release-zip`. On a PC that already has R 4.6 and RStudio: put the course at `C:\IWT-Course`, unzip so `C:\IWT-Course\offline\bin\windows\contrib\4.6\PACKAGES` exists (not nested one folder deeper), open `IWT-Course.Rproj` and run `source("scripts/pkgs.R")`.

## Limits

- **Windows and R 4.6 only.**
- Prepared for the package set this course installs; it is not a general CRAN mirror.
- After a successful offline install you can delete `offline/` to save disk space; the packages stay in your R library. Keep the stick if you may need to reinstall.
