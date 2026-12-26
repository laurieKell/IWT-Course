# Running the notebooks

Open `IWT-Course.Rproj`. Install the course packages once with `source("scripts/pkgs.R")`. Then knit a notebook from `Rmd/`, or extract the code with `knitr::purl` and `source` the script from `scripts/`.

```r
# working directory: the project folder (IWT-Course)
knitr::purl("Rmd/02.0_cond-om.Rmd", output = "scripts/02.0_cond-om.R")

# working directory: scripts
source("02.0_cond-om.R")
```

Replace `02.0_cond-om` with the notebook you are running. Knit every notebook in course order with `source("scripts/knit-all.R")` from the project folder.

Code in the knitted page is hidden. The `Code` tab at the top of the page, or the `show/hide` tab for each chunk, reveals it.

Folders sit one level under the project folder, so notebooks use paths such as `../data`, `../om`, and `../methods`.

Shared helpers live in `methods/`: `course-style.R` (stock labels, colours, theme, and `cv2lsd()`), `jabba-mode.R` (Pella priors and the JABBA mode fit), and `sim-fishery.R` (the length simulator). Notebooks `source` those files.

Each notebook still says what it reads and writes. A few notebooks also need a script first; that extra step stays in the notebook.
