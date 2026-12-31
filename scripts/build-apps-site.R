# Export every app in shiny/ to a static site that runs in the browser.
# Usage (project root): Rscript scripts/build-apps-site.R [output folder]
# Needs the shinylive package, and internet the first time.
# View the result with httpuv::runStaticServer("apps-site").

if (!dir.exists("shiny"))
  stop("Run from the project folder.")
if (!requireNamespace("shinylive", quietly = TRUE))
  stop("Install shinylive first: install.packages(\"shinylive\")")

args <- commandArgs(trailingOnly = TRUE)
site <- if (length(args)) args[1] else "apps-site"

# Index page, in session order. A new app needs a row here.
apps <- read.csv(text = '
app,who,title,question
status-page,Managers,Status page,What if the estimates move across a line?
production,Managers,Production function,What if the production curve has another shape?
catch-options,Managers,Catch options,What if we catch this much every year?
frameworks,Managers,Frameworks,What if one framework changes its answer?
psa,Managers,PSA,What if a measure lowers susceptibility?
risk-buffer,Managers,Risk buffer,"What if we know less, or accept less risk?"
robustness,Managers,Robustness,What if the assessment is wrong?
information,Managers,Information,"What if we could buy better data, or better control?"
mcs,Managers,MCS,What if we cannot see it?
prior,Scientists,Prior,What do life-history traits say about productivity?
', stringsAsFactors = FALSE)

found <- basename(list.dirs("shiny", recursive = FALSE))
if (!setequal(found, apps$app))
  stop("The index and shiny/ differ: ",
       paste(c(setdiff(found, apps$app), setdiff(apps$app, found)), collapse = ", "))

unlink(site, recursive = TRUE)
for (a in apps$app)
  shinylive::export(file.path("shiny", a), site, subdir = a, quiet = TRUE)

cards <- function(who) {
  x <- apps[apps$who == who, ]
  c(sprintf("<h2>%s</h2>", who), "<ul>",
    sprintf("<li><a href=\"%s/\"><strong>%s</strong><span>%s</span></a></li>",
            x$app, x$title, x$question),
    "</ul>")
}

writeLines(c(
  "<!doctype html>", "<html lang=\"en-GB\">", "<head>", "<meta charset=\"utf-8\">",
  "<meta name=\"viewport\" content=\"width=device-width, initial-scale=1\">",
  "<title>IWT shark course: what-if apps</title>",
  "<style>",
  "body{font:17px/1.5 system-ui,sans-serif;color:#1c2b33;background:#fff;max-width:60rem;margin:0 auto;padding:2rem 1.25rem}",
  "h1{font-size:1.75rem;margin:0 0 .5rem}h2{font-size:1.2rem;margin:2rem 0 .75rem}",
  "ul{list-style:none;padding:0;margin:0;display:grid;gap:.75rem;grid-template-columns:repeat(auto-fill,minmax(16rem,1fr))}",
  "li a{display:block;height:100%;box-sizing:border-box;padding:.9rem 1rem;border:1px solid #c3ced4;border-radius:6px;color:inherit;text-decoration:none}",
  "li a:hover,li a:focus{border-color:#0b5d7a;background:#f1f7f9}",
  "strong{display:block;color:#0b5d7a}p a{color:#0b5d7a}",
  "</style>", "</head>", "<body>",
  "<h1>IWT shark course: what-if apps</h1>",
  "<p>Change one thing, read the answer, then say what you would advise. The apps run in your browser. The first one can take a minute to start.</p>",
  cards("Managers"), cards("Scientists"),
  "<p style=\"margin-top:2rem\"><a href=\"https://github.com/laurieKell/IWT-Course\">Course material on GitHub</a></p>",
  "</body>", "</html>"), file.path(site, "index.html"))

message("Built ", nrow(apps), " apps in ", site)
