# Install the course (attendees)

Do this before the first session. Use A if you were given a USB stick, otherwise B.

## A. From the USB stick (Windows, no internet needed)

You need administrator rights and about 8 GB of free disk. R and RStudio do not need to be installed first.

1. Open the `IWT-USB` folder on the stick and double-click `INSTALL.cmd`. Accept the administrator prompts.
2. Press Enter to put the course in `C:\IWT-Course`.
3. Wait 10 to 25 minutes. The window can look blank or frozen; leave it open. It ends with `Done.`
4. Go to [Check the installation](#check-the-installation).

If the installer stops, run it again: finished steps are skipped. For other problems see [Troubleshooting](offline-bundle.md#troubleshooting).

## B. From the internet (Windows, macOS or Linux)

1. Install [R 4.6](https://cran.r-project.org/) and [RStudio](https://posit.co/download/rstudio-desktop/). Then, for your system:
   - Windows: install [Rtools45](https://cran.r-project.org/bin/windows/Rtools/). Only notebook `04.1` needs it.
   - macOS: run `xcode-select --install` and `brew install gsl` in a terminal.
   - Linux: install a compiler and GSL, for example `sudo apt install build-essential libgsl-dev`.
2. On the [course page](https://github.com/laurieKell/IWT-Course) choose **Code, Download ZIP**, and unzip it.
3. Open `IWT-Course.Rproj` in RStudio and run in the console:

   ```r
   source("scripts/pkgs.R")
   ```

   It ends with `All course packages are installed.`

## Check the installation

Open `IWT-Course.Rproj` in RStudio and run in the console:

```r
source("scripts/knit-all.R")
```

This creates the data sets and knits every notebook in course order. One model fit in `04.1` takes about 8 minutes on its own. The pages are written to `Rmd/`, and the pass or fail of each notebook to `Rmd/knit-check/knit-summary.csv`. If any fail, send that file to the course team before the first session.

Bring data for your own stock if you can: [what to collect](../../mystock/README.md#before-the-course).

Next: [Running the notebooks](running-notebooks.md), then the [simple examples](../../examples/README.md).
