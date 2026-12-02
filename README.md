# Data Science Portfolio: Zhanibek Ilyassov

A static portfolio website (HTML, CSS, JavaScript; no backend) with three data science projects. Built for SDS 307 Modern Regression Analysis, Homework 3. Works on GitHub Pages with relative paths only.

## About me
Data science student interested in regression, Bayesian statistics and machine learning. I like checking whether a result still holds when the assumptions change.

## Technical skills
Python (pandas, NumPy, scikit-learn, statsmodels, Matplotlib), R (base R), Jupyter, logistic regression, Bayesian inference (Beta-Binomial, Normal), Monte Carlo simulation, decision trees and random forests, data visualization.

## Projects
| Project | Question | Main result | Tools |
|---|---|---|---|
| [Predicting Reported Affairs with Logistic Regression](projects/affairs-logistic-regression/) | Which survey answers predict a reported affair? | 69.2% test accuracy vs 62.0% baseline; ROC AUC 0.73 | Python, scikit-learn, statsmodels |
| [Bayesian Prior Sensitivity: Smoking and Lung Cancer Subtype](projects/bayesian-lung-cancer/) (group project) | Do conclusions change with different priors? | Squamous share about 30 points higher in current vs never smokers (13–20 under strong priors); 1.8 years age gap | R, Bayesian statistics |
| [Decision Trees and Random Forests](projects/decision-trees-random-forest/) | Does a forest beat a single tree? | 95.6% vs 91.2% test accuracy | Python, scikit-learn |

Each project folder has its own README, code, data source note and figures.

## Reproduce
```bash
# Python projects (Python 3.10+)
cd projects/affairs-logistic-regression      # or decision-trees-random-forest
pip install -r requirements.txt
jupyter nbconvert --to notebook --execute --inplace analysis.ipynb

# R project (R >= 4.0, base R only)
cd projects/bayesian-lung-cancer
Rscript analysis.R data/rq1_smoking_data.csv data/rq2_age_data.csv results_new
pip install -r requirements.txt && python verify_results.py   # optional independent check
```

## Deploy on GitHub Pages
1. Create a **public** repository (for example `data-science-portfolio`) on github.com.
2. Upload the contents of this folder so that `index.html` is in the repository root.
3. Open **Settings → Pages**. Under *Build and deployment* choose **Deploy from a branch**, branch **main**, folder **/ (root)**, then Save.
4. After 1–3 minutes the site is at `https://<your-username>.github.io/<repository-name>/`.
5. Open that link in a private window and click every project, figure and code link.

## Notes
- Contact links (email, LinkedIn, GitHub) are not included yet; add them in `index.html` (see the commented block near the end).
- The Bayesian project's R script was not re-run in the build environment; see its README.

## Contact
Add your email / LinkedIn / GitHub here.
