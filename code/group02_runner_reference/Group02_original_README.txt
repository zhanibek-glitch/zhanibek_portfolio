README: reproducing the group analysis
======================================

Project: Bayesian analysis of smoking history, age and histological subtype in non-small cell
lung cancer (cBioPortal, nsclc_tcga_broad_2016, 1144 patients).
Group: Group02 (group 2).

How to run
----------
1. Install R (written and tested with R 4.6.1). Only base R is used, no extra packages.
2. Keep Group02_Analysis.R and the folder code/ together.
3. Run:   Rscript Group02_Analysis.R
   An internet connection is needed once: Part 1 downloads the two clinical tables from
   media.githubusercontent.com/media/cBioPortal/datahub/master/public/nsclc_tcga_broad_2016/.
   Run time: 8 to 22 seconds in repeated runs (R 4.6.1, Windows 11); depends on the download.
4. Everything is written to results/. Random seeds are set inside each part, so a rerun gives
   identical numbers. results/Part5_results/numbers_check.csv compares 17 numbers reported by
   the group with the numbers reproduced in the same run; all 17 match.

Files
-----
code/part1_eda.R                    Part 1: data loading, cleaning, descriptive tables and figures
code/part2_rq1.R                    Part 2: RQ1 smoking history and subtype, Beta-Binomial
code/part3_rq2.R                    Part 3: RQ2 age and subtype, Normal-Normal
code/part4_priors_sensitivity.R     Part 4: prior sensitivity for RQ1 and RQ2
code/part5_model_checking.R         Part 5: posterior predictive checks, numbers check
results/                            all tables and figures; sessionInfo.txt lists the R setup
data/rq1_smoking_data.csv           analysis table for RQ1 (1087 patients), as written by Part 1
data/rq2_age_data.csv               analysis table for RQ2 (955 patients), as written by Part 1
Part 3 uses objects created by Part 1, so the parts run in one R session, in this order.
The two files in data/ are copies of what Part 1 writes, kept so the analysis tables can be inspected
without downloading. The code does not read data/; it downloads the cBioPortal source tables itself and
rewrites these files in results/. Columns: PATIENT_ID (public TCGA id), AGE, SMOKING_HISTORY,
CANCER_TYPE_DETAILED, SMOKING_GROUP, SUBTYPE, SQUAMOUS. No names or contact data.
Redistribution: the data are public cBioPortal/TCGA tables; the terms of use were checked by
Bereket Kartbayev.

Who wrote what (shared code, roles acknowledged)
------------------------------------------------
Part 1: Malika.  Part 2: Miras.  Part 3: Raybek.  Part 4: Zhanibek.  Parts 1-4 are included
unchanged from the versions their authors supplied.
Part 4 history: a first draft was written with the AI assistant Claude Code (Anthropic) at Bereket's
request; Zhanibek then revised it (input checks, corrected method label, grid stability check, extra
figures). His own README states that ChatGPT was also used for code revision, RQ1 verification,
figures and report drafting. The revised script was run by Bereket on 2026-11-26 in R 4.6.1 on the
group's data (exit code 0, grid check Stable = TRUE, numbers identical to the first draft).
Part 5 and the runner Group02_Analysis.R were drafted with Claude Code (Anthropic) at Bereket's
request, because Part 5 needed a single reproducible run. Purpose of the AI help: drafting and
debugging R code and checking the reasoning.
[Fill in: who reviewed and ran these files, and the date.]

AI use is disclosed here as the course guidelines require. Every submitter must understand the
code and be able to explain it.
