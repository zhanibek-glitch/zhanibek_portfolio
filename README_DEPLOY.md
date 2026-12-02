# Zhanibek Ilyassov — Data Science Portfolio

This folder contains a static portfolio website prepared for SDS 307 Homework 3.

## Contents
- `index.html` — the portfolio website.
- `assets/` — key plots used in the project descriptions.
- `code/HW2_Ilyassov_Zhanibek.ipynb` — the regression homework notebook.
- `code/HW2_Ilyassov_Zhanibek.py` — Python export of the notebook's code cells.
- `code/bayesian_part4/` — original Part 4 R script, both cleaned input CSVs, output tables, original R plots, session information and run-verification notes.
- `code/bayesian_part4_package.zip` — convenient archive of the complete Part 4 package.
- `code/group02_runner_reference/` — original group runner and README for provenance. The full `code/` folder referenced by that runner was not included in the supplied files.

## Publish with GitHub Pages
1. Create or open a public GitHub repository for the portfolio.
2. Upload the contents of this folder (not the ZIP file itself): `index.html`, `assets/`, and `code/`.
3. In the repository, open **Settings → Pages**.
4. Under Build and deployment, choose **Deploy from a branch**, select `main` and `/ (root)`, then save.
5. Wait for GitHub Pages to publish the page.
6. Open the public URL in a private/incognito browser window. The assignment requires a link that works without signing in.
7. Submit that public URL on Moodle.

## Reproducibility notes
- OpenLibrary: the notebook is in the public GitHub repository linked in `index.html`. It scrapes the OpenLibrary fiction search results and creates the CSV during execution; the CSV is not currently committed to the repository.
- Fair Affairs: the notebook uses the Fair dataset exposed by `statsmodels`. Install packages with `pip install -r code/requirements.txt`.
- Bayesian NSCLC: extract `code/bayesian_part4_package.zip` or open `code/bayesian_part4/`, then run `Rscript part4_priors_sensitivity.R` from that folder. It uses base R and the two included cleaned CSV files. The group verification note records the original Posit Cloud run. The separate full Group 02 runner still needs the complete `code/` directory described in its README.

## Attribution and disclosure
The Bayesian project is a Group 02 project. Zhanibek Ilyassov's contribution is Part 4 — Prior Sensitivity Analysis. Other contributors are credited in the website according to the supplied README. The source README records use of Claude Code and ChatGPT for code drafting/revision, numerical checking, figures and report preparation. This portfolio also used AI assistance for editing and packaging; the project authorship and analytical roles are not changed by that assistance.

## Assignment checklist
- Main page: name, introduction, skills, project list, experience/highlights and contact link.
- Three projects: question, data, method, main result, key plot and what I learned.
- Code/data: project code and source links are provided; see the reproducibility notes for the two source packages that require additional data/files.
- Writing/plots: plain-language descriptions, labeled plots and explicit limitations.
