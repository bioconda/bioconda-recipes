suppressPackageStartupMessages(library(phylogenize))
stopifnot(as.character(packageVersion("phylogenize")) == "2.1.5")
description <- packageDescription("phylogenize")
fields <- unlist(description[c("Depends", "Imports")], use.names=FALSE)
packages <- unique(trimws(gsub("\\s*\\([^)]*\\)", "",
    unlist(strsplit(paste(fields, collapse=","), ",")))))
packages <- setdiff(packages[nzchar(packages)], "R")
missing <- packages[!vapply(packages, requireNamespace, logical(1), quietly=TRUE)]
if (length(missing)) stop("Missing R dependencies: ", paste(missing, collapse=", "))
for (package in c("ANCOMBC", "Maaslin2", "clusterProfiler", "mia")) {
    tryCatch(loadNamespace(package), error=function(e) {
        stop("Cannot load ", package, ": ", conditionMessage(e))
    })
}
stopifnot(requireNamespace("POMS", quietly=TRUE))
stopifnot(as.character(packageVersion("POMS")) == "1.0.1")
stopifnot("POMS_pipeline" %in% getNamespaceExports("POMS"))
stopifnot("solve" %in% getNamespaceExports("CVXR"))
stopifnot("unifrac" %in% getNamespaceExports("rbiom"))
stopifnot("render_gene_report" %in% getNamespaceExports("phylogenize"))
stopifnot(phylogenize::pz.options("aldex3_scale") == "tss")
stopifnot(phylogenize::pz.options("aldex3_gamma") == 0.5)
for (asset in c("phylogenize-report.Rmd", "phylogenize-gene-report.Rmd",
                "gene-plots.js", "report-taxa.js", "report-taxa.css")) {
    stopifnot(file.exists(system.file("rmd", asset, package="phylogenize")))
}
stopifnot(rmarkdown::pandoc_available())
stopifnot(all(nzchar(Sys.which(c("vsearch", "zip")))))
message("phylogenize checks passed: imports, abundance dependencies, and current report assets.")
