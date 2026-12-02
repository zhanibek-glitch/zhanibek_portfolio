# Group analysis: one run from raw data to every number and figure in the report.
# Usage: Rscript Group02_Analysis.R      (internet needed once: Part 1 downloads the cBioPortal tables)
# Keep the folder code/ next to this file. Results are written to results/.
#
# Part 1 EDA and data preparation        code/part1_eda.R
# Part 2 RQ1 smoking and subtype         code/part2_rq1.R
# Part 3 RQ2 age and subtype             code/part3_rq2.R
# Part 4 priors and sensitivity          code/part4_priors_sensitivity.R
# Part 5 model checking, numbers check   code/part5_model_checking.R

file_arg <- grep("^--file=", commandArgs(FALSE), value = TRUE)
script_dir <- if (length(file_arg)) dirname(normalizePath(sub("^--file=", "", file_arg[1]))) else getwd()
code_dir <- file.path(script_dir, "code")
run_results_dir <- file.path(script_dir, "results")  # not results_dir: Part 3 reuses that name
stopifnot(dir.exists(code_dir))
dir.create(run_results_dir, showWarnings = FALSE)
setwd(run_results_dir)

# Part 1 calls View(), which needs a graphical session.
View <- function(...) invisible(NULL)

# The parts share objects (Part 3 uses the tables built in Part 1), so they run in one session.
for (part in c("part1_eda.R", "part2_rq1.R", "part3_rq2.R",
               "part4_priors_sensitivity.R", "part5_model_checking.R")) {
  message("Running ", part, " ...")
  source(file.path(code_dir, part))
}

writeLines(capture.output(sessionInfo()), "sessionInfo.txt")
message("Done. Results are in ", run_results_dir)
