# Data source: Breast Cancer Wisconsin (Diagnostic)

- **Original source:** Street, Wolberg and Mangasarian (1993), UCI Machine Learning Repository, "Breast Cancer Wisconsin (Diagnostic)".
- **How it is loaded:** `sklearn.datasets.load_breast_cancer()` (ships with scikit-learn; no download needed).
- **One row:** one breast tumor sample described by measurements of cell nuclei from a digitized image.
- **Dimensions:** 569 rows x 30 numeric features + 1 label (212 malignant = 0, 357 benign = 1). No missing values, so preprocessing is limited to the train/test split: 455 training rows, 114 test rows (`test_size=0.2`, `stratify=y`, `random_state=42`).
- **Privacy:** no patient identifiers.
