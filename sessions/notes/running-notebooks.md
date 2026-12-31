# Running the notebooks

Open `IWT-Course.Rproj`. Install the course packages once with `source("scripts/pkgs.R")`. Then knit a notebook from `Rmd/`, or extract the code with `knitr::purl` and `source` the script from `scripts/`.

```r
# working directory: the project folder (IWT-Course)
knitr::purl("Rmd/02.0_cond-om.Rmd", output = "scripts/02.0_cond-om.R")

# working directory: scripts
source("02.0_cond-om.R")
```

Replace `02.0_cond-om` with the notebook you are running. Git ignores these purled scripts. Knit every notebook in course order with `source("scripts/knit-all.R")` from the project folder.

Code in the knitted page is hidden. The `Code` tab at the top of the page, or the `show/hide` tab for each chunk, reveals it.

Folders sit one level under the project folder, so notebooks use paths such as `../data`, `../om`, and `../methods`.

Most course notebooks `source` `methods/course-style.R` for stock labels, colours, the plot theme, and `cv2lsd()`. `methods/jabba-om.R` holds the JABBA priors taken from an operating model, used by `04.0`, `06.0`, `07.0` and `08.0`. `methods/jabba-cpue.R` prepares the catch and indices from the SS3 extracts, used by `07.1` and `examples/11`. The SS3 read, the mode fit and the length simulation are written in the notebooks that use them.

Each notebook still says what it reads and writes. A few notebooks also need a script first; that extra step stays in the notebook.
