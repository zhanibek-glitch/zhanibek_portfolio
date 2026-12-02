"""Independent Python check of the R results (Part 4 prior sensitivity).

Recomputes the main RQ1 and RQ2 numbers from the two data files with numpy/scipy and
compares them with the CSV files written by the original R script (analysis.R).
Also draws two clean summary figures from those CSV files.
Run from this folder:  python verify_results.py
"""
from pathlib import Path
import numpy as np
import pandas as pd
import matplotlib.pyplot as plt
from scipy import integrate, stats

RNG = np.random.default_rng(2074)
HERE = Path(__file__).parent
smoking = pd.read_csv(HERE / "data/rq1_smoking_data.csv")
ages = pd.read_csv(HERE / "data/rq2_age_data.csv").dropna(subset=["AGE"])
r_contrasts = pd.read_csv(HERE / "results/rq1_sensitivity_contrasts.csv")
r_rq2 = pd.read_csv(HERE / "results/rq2_sensitivity.csv")
checks = []

# ---- RQ1: Beta-Binomial -----------------------------------------------------
groups = ["Never", "Former", "Current"]
n = smoking.groupby("SMOKING_GROUP").size()[groups]
y = smoking.groupby("SMOKING_GROUP").SQUAMOUS.sum()[groups]
print("RQ1 counts (squamous / patients):", {g: f"{y[g]}/{n[g]}" for g in groups}, "total", n.sum())
priors = {"Beta(1,1)": (1, 1), "Beta(0.5,0.5)": (.5, .5), "Beta(2,2)": (2, 2),
          "Beta(3,7)": (3, 7), "Beta(30,70)": (30, 70), "Beta(60,40)": (60, 40)}
for name, (a0, b0) in priors.items():
    a = a0 + y; b = b0 + n - y
    exact_mean = 100 * (a["Current"] / (a["Current"] + b["Current"]) - a["Never"] / (a["Never"] + b["Never"]))
    p_nonpos = integrate.quad(lambda p: stats.beta.pdf(p, a["Current"], b["Current"]) *
                              stats.beta.sf(p, a["Never"], b["Never"]), 0, 1, epsabs=1e-14, epsrel=1e-12)[0]
    row = r_contrasts[(r_contrasts.Prior == name) & (r_contrasts.Contrast == "Current - Never")].iloc[0]
    draws = 100 * (RNG.beta(a["Current"], b["Current"], 100_000) - RNG.beta(a["Never"], b["Never"], 100_000))
    checks.append((f"RQ1 {name} exact mean", exact_mean, row.Exact_mean_pp, 1e-6))
    checks.append((f"RQ1 {name} P(diff <= 0)", p_nonpos, row.P_nonpositive, 1e-8))
    checks.append((f"RQ1 {name} MC mean vs R", draws.mean(), row.Mean_pp, 0.15))

# ---- RQ2: Normal-Normal with fixed variance ---------------------------------
x = {g: ages.loc[ages.SUBTYPE == g, "AGE"].to_numpy() for g in ["Adenocarcinoma", "Squamous"]}
n2 = {g: len(v) for g, v in x.items()}
print("RQ2 sizes:", n2, "total", sum(n2.values()))
for label, m0, s0 in [("N(70,10^2) main", 70, 10), ("N(70,5^2)", 70, 5), ("N(70,20^2)", 70, 20),
                      ("N(65,10^2)", 65, 10), ("N(70,100^2) near-flat", 70, 100)]:
    post_var, post_mean = {}, {}
    for g, v in x.items():
        post_var[g] = 1 / (1 / s0**2 + len(v) / v.var(ddof=1))
        post_mean[g] = post_var[g] * (m0 / s0**2 + len(v) * v.mean() / v.var(ddof=1))
    delta = post_mean["Squamous"] - post_mean["Adenocarcinoma"]
    sd = np.sqrt(post_var["Squamous"] + post_var["Adenocarcinoma"])
    row = r_rq2[(r_rq2.Scenario == label) & (r_rq2.Variance == "fixed (plug-in)")].iloc[0]
    checks.append((f"RQ2 {label} mean", delta, row.Mean_years, 1e-6))
    checks.append((f"RQ2 {label} lower 95%", delta - 1.959964 * sd, row.Lower_95, 1e-4))
    checks.append((f"RQ2 {label} P(diff > 2)", stats.norm.sf(2, delta, sd), row.P_over_2_years, 1e-6))

report = pd.DataFrame(checks, columns=["check", "python", "R_output", "tolerance"])
report["match"] = (report.python - report.R_output).abs() <= report.tolerance
print(report.to_string(index=False, float_format=lambda v: f"{v:.6f}"))
print(f"\n{int(report.match.sum())} of {len(report)} checks match the R output.")
report.to_csv(HERE / "results/python_verification.csv", index=False)

# ---- Clean summary figures from the R result files --------------------------
main = r_contrasts[r_contrasts.Contrast == "Current - Never"].iloc[::-1]
fig, ax = plt.subplots(figsize=(7.5, 4))
ax.errorbar(main.Mean_pp, range(len(main)), xerr=[main.Mean_pp - main.Lower_95_pp, main.Upper_95_pp - main.Mean_pp],
            fmt="o", color="#1c4e68", capsize=3)
ax.axvline(0, ls="--", color="gray")
ax.set_yticks(range(len(main)), main.Prior)
ax.set(title="Smokers vs never-smokers: share of squamous cancer, by prior choice",
       xlabel="Current smokers minus never-smokers (percentage points, mean and 95% credible interval)",
       ylabel="Prior distribution for each group's proportion")
fig.tight_layout(); fig.savefig(HERE / "figures/clean_rq1_contrast.png", dpi=180); plt.close(fig)

r_rq2["label"] = r_rq2.Scenario.str.replace(" strong, off-centre", "") + " | " + r_rq2.Variance.str.split(" ").str[0]
rq2 = r_rq2.iloc[::-1]
fig, ax = plt.subplots(figsize=(7.5, 4.4))
ax.errorbar(rq2.Mean_years, range(len(rq2)), xerr=[rq2.Mean_years - rq2.Lower_95, rq2.Upper_95 - rq2.Mean_years],
            fmt="o", color="#1c4e68", capsize=3)
ax.axvline(0, ls="--", color="gray")
ax.set_yticks(range(len(rq2)), rq2.label)
ax.set(title="Age at diagnosis: squamous vs adenocarcinoma, by prior choice",
       xlabel="Squamous minus adenocarcinoma (years, mean and 95% credible interval)",
       ylabel="Prior | variance treatment")
fig.tight_layout(); fig.savefig(HERE / "figures/clean_rq2_age_difference.png", dpi=180); plt.close(fig)
