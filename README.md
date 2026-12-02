# Decision Trees and Random Forests: Classifying Breast Tumors

Compares one decision tree with a random forest on the Breast Cancer Wisconsin (Diagnostic) data. Based on Machine Learning Lab Work 13.

**Key results (114 test samples):** decision tree accuracy 91.23%, random forest 95.61%. Best test accuracy among tree depths: depth 3 (94.74%). Top forest feature: worst area.

## Files
`analysis.ipynb` (executed notebook), `analysis.html` (web page version), `figures/`, `data_source.md`, `requirements.txt`.

## Run
```bash
pip install -r requirements.txt
jupyter nbconvert --to notebook --execute --inplace analysis.ipynb
```
Random seed: `random_state=42`. Tested with Python 3.12, scikit-learn 1.9.1.

## What changed from the original lab
All numbers are identical to the submitted lab. Added: saved figures, a metric comparison chart, and a short note that one 80/20 split is a small test. Unused imports and display-only cells were removed.
