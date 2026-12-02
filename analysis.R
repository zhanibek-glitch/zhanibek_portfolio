# Part 4. Priors and sensitivity for RQ1 (Beta-Binomial) and RQ2 (Normal-Normal)
# Run from a folder with rq1_smoking_data.csv and rq2_age_data.csv, or pass paths:
# Rscript part4_priors_sensitivity.R path/rq1_smoking_data.csv path/rq2_age_data.csv path/output_dir
# Base R only. Output defaults to Part4_results.

args <- commandArgs(trailingOnly = TRUE)
rq1_path <- if (length(args) >= 1L) args[1] else "rq1_smoking_data.csv"
rq2_path <- if (length(args) >= 2L) args[2] else "rq2_age_data.csv"
out_dir <- if (length(args) >= 3L) args[3] else "Part4_results"
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

set.seed(2074)
z95 <- qnorm(0.975)
n_draws <- 100000L


# A. RQ1 data: squamous counts by smoking group ---------------------------

groups <- c("Never", "Former", "Current")
smoking <- read.csv(rq1_path, colClasses = c(PATIENT_ID = "character"))
stopifnot(
  all(c("SMOKING_GROUP", "SQUAMOUS") %in% names(smoking)),
  !anyNA(smoking$SMOKING_GROUP), !anyNA(smoking$SQUAMOUS),
  setequal(smoking$SMOKING_GROUP, groups),
  all(smoking$SQUAMOUS %in% c(0, 1)))

n1 <- vapply(groups, function(g) sum(smoking$SMOKING_GROUP == g), numeric(1))
y1 <- vapply(groups, function(g) sum(smoking$SQUAMOUS[smoking$SMOKING_GROUP == g]), numeric(1))


# B. RQ1 priors ---------------------------------------------------------------

# ESS = a + b is the prior "sample size": how many patients the prior is worth.
priors1 <- data.frame(
  Prior = c("Beta(1,1)", "Beta(0.5,0.5)", "Beta(2,2)", "Beta(3,7)", "Beta(30,70)", "Beta(60,40)"),
  a = c(1, 0.5, 2, 3, 30, 60),
  b = c(1, 0.5, 2, 7, 70, 40),
  Role = c("main (uniform)", "Jeffreys", "weak, centred at 0.5",
           "mild, prior mean 0.3", "stress test, mean 0.3, ESS 100",
           "stress test, mean 0.6, ESS 100")
)
priors1$Prior_mean <- priors1$a / (priors1$a + priors1$b)
priors1$Prior_ESS <- priors1$a + priors1$b
write.csv(priors1, file.path(out_dir, "rq1_priors.csv"), row.names = FALSE)

group_rows <- do.call(rbind, lapply(seq_len(nrow(priors1)), function(i) {
  a <- priors1$a[i] + y1
  b <- priors1$b[i] + n1 - y1
  data.frame(
    Prior = priors1$Prior[i], Group = groups, n = n1, y = y1,
    Prior_weight_pct = 100 * priors1$Prior_ESS[i] / (priors1$Prior_ESS[i] + n1),
    Post_mean_pct = 100 * a / (a + b),
    Lower_95_pct = 100 * qbeta(0.025, a, b),
    Upper_95_pct = 100 * qbeta(0.975, a, b),
    row.names = NULL)
}))

contrasts <- data.frame(First = c("Current", "Former", "Current"),
                        Second = c("Never", "Never", "Former"))

contrast_rows <- do.call(rbind, lapply(seq_len(nrow(priors1)), function(i) {
  a <- priors1$a[i] + y1
  b <- priors1$b[i] + n1 - y1
  draws <- lapply(groups, function(g) rbeta(n_draws, a[g], b[g]))
  names(draws) <- groups
  do.call(rbind, lapply(seq_len(nrow(contrasts)), function(j) {
    f <- contrasts$First[j]
    s <- contrasts$Second[j]
    d <- 100 * (draws[[f]] - draws[[s]])
    # P(Delta <= 0) = P(p_second >= p_first), evaluated by numerical quadrature (no Monte Carlo error)
    p_nonpositive <- integrate(function(p) {
      dbeta(p, a[f], b[f]) * pbeta(p, a[s], b[s], lower.tail = FALSE)
    }, lower = 0, upper = 1, rel.tol = 1e-10, abs.tol = 1e-16)$value
    data.frame(
      Prior = priors1$Prior[i], Contrast = paste(f, "-", s),
      Mean_pp = mean(d),
      Lower_95_pp = unname(quantile(d, 0.025)),
      Upper_95_pp = unname(quantile(d, 0.975)),
      MCSE_mean_pp = sd(d) / sqrt(n_draws),
      P_nonpositive = p_nonpositive,
      Exact_mean_pp = unname(100 * (a[f] / (a[f] + b[f]) - a[s] / (a[s] + b[s]))),
      P_positive = 1 - p_nonpositive,
      row.names = NULL)
  }))
}))

# Consistency check with the RQ1 analysis (Miras): same likelihood, same posterior under Beta(1,1)
main1 <- group_rows[group_rows$Prior == "Beta(1,1)", ]
team_rq1_mean_pct <- c(Never = 16.81, Former = 46.53, Current = 46.89)
stopifnot(all(abs(main1$Post_mean_pct - team_rq1_mean_pct[main1$Group]) < 0.01))

write.csv(group_rows, file.path(out_dir, "rq1_sensitivity_groups.csv"), row.names = FALSE)
write.csv(contrast_rows, file.path(out_dir, "rq1_sensitivity_contrasts.csv"), row.names = FALSE)

primary1 <- contrast_rows[contrast_rows$Contrast == "Current - Never", ]

png(file.path(out_dir, "rq1_prior_sensitivity.png"), width = 1700, height = 800, res = 150)
par(mfrow = c(1, 2), las = 1)

par(mar = c(4.5, 6.5, 3.5, 1))
rows <- rev(seq_len(nrow(primary1)))
plot(primary1$Mean_pp, rows, pch = 16, col = "#145374", yaxt = "n", ylab = "",
     xlim = range(0, primary1$Lower_95_pp, primary1$Upper_95_pp),
     ylim = c(0.5, nrow(primary1) + 0.5),
     xlab = "Current - Never (percentage points)",
     main = "RQ1: contrast under each prior")
axis(2, at = rows, labels = primary1$Prior, cex.axis = 0.8)
segments(primary1$Lower_95_pp, rows, primary1$Upper_95_pp, rows, col = "#145374", lwd = 2)
abline(v = 0, lty = 2, col = "#596472")

par(mar = c(4.5, 4.5, 3.5, 1))
p_grid <- seq(0, 0.7, length.out = 700)
prior_cols <- c("#145374", "#277DA8", "#7FB3D5", "#D66A36", "#7A4E9C", "#2E8B57")
plot(p_grid, dbeta(p_grid, 1 + y1["Never"], 1 + n1["Never"] - y1["Never"]), type = "n",
     ylim = c(0, 14), xlab = "Squamous proportion among never smokers", ylab = "Posterior density",
     main = "RQ1: Never group (n = 111)")
for (i in seq_len(nrow(priors1))) {
  lines(p_grid, dbeta(p_grid, priors1$a[i] + y1["Never"], priors1$b[i] + n1["Never"] - y1["Never"]),
        col = prior_cols[i], lwd = 2)
}
abline(v = y1["Never"] / n1["Never"], lty = 3, col = "#596472")
legend("topright", legend = priors1$Prior, col = prior_cols, lwd = 2, bty = "n", cex = 0.75)
invisible(dev.off())


# C. RQ2 data: ages by subtype -------------------------------------------

subtypes <- c("Adenocarcinoma", "Squamous")
age <- read.csv(rq2_path)
stopifnot(all(c("AGE", "SUBTYPE") %in% names(age)), all(subtypes %in% age$SUBTYPE))
age <- age[!is.na(age$AGE), ]
stopifnot(is.numeric(age$AGE), all(is.finite(age$AGE)), !anyNA(age$SUBTYPE))

x2 <- lapply(subtypes, function(g) age$AGE[age$SUBTYPE == g])
names(x2) <- subtypes
n2 <- vapply(x2, length, numeric(1))
xbar <- vapply(x2, mean, numeric(1))
s2 <- vapply(x2, var, numeric(1))
stopifnot(all(n2 > 1), all(is.finite(s2)), all(s2 > 0))
write.csv(data.frame(Group = subtypes, n = n2, Mean_age = xbar, Variance = s2),
          file.path(out_dir, "rq2_data_summary.csv"), row.names = FALSE)


# D. RQ2: Normal priors with the sample variance held fixed (plug-in) ----------

scenarios <- data.frame(
  Scenario = c("N(70,10^2) main", "N(70,5^2)", "N(70,20^2)", "N(65,10^2)",
               "N(70,100^2) near-flat", "N(60,5^2) strong, off-centre"),
  Prior_mean = c(70, 70, 70, 65, 70, 60),
  Prior_sd = c(10, 5, 20, 10, 100, 5)
)

fixed_rows <- do.call(rbind, lapply(seq_len(nrow(scenarios)), function(i) {
  v <- 1 / (1 / scenarios$Prior_sd[i]^2 + n2 / s2)
  m <- v * (scenarios$Prior_mean[i] / scenarios$Prior_sd[i]^2 + n2 * xbar / s2)
  delta <- unname(m["Squamous"] - m["Adenocarcinoma"])
  delta_sd <- sqrt(sum(v))
  data.frame(
    Scenario = scenarios$Scenario[i], Variance = "fixed (plug-in)",
    Mean_years = delta,
    Lower_95 = delta - z95 * delta_sd, Upper_95 = delta + z95 * delta_sd,
    P_positive = pnorm(0, delta, delta_sd, lower.tail = FALSE),
    P_over_2_years = pnorm(2, delta, delta_sd, lower.tail = FALSE),
    MCSE_mean = NA_real_, row.names = NULL)
}))

# Consistency check with the RQ2 analysis (Raybek): main scenario Delta mean = 1.793
stopifnot(abs(fixed_rows$Mean_years[1] - 1.793) < 0.001)


# E. RQ2: unknown variance, independent grid-based draws (removes the plug-in approximation) ---

# Integrating mu out gives p(sigma2 | y) up to a constant, evaluated on a fine grid.
# sigma2 is approximated by a finite grid; mu | sigma2, y is an exact conditional Normal. The draws are
# independent (direct Monte Carlo, as in Week 11): no burn-in, no convergence diagnostics.
# Prior: sigma2 ~ Inverse-Gamma(a0, b0) with a0 = b0 = 0.001 (vague).
variance_grid <- function(x, m0, s0, a0 = 0.001, b0 = 0.001,
                          grid_size = 4000L, bounds = c(0.3, 3)) {
  n <- length(x)
  xbar <- mean(x)
  ss <- sum((x - xbar)^2)
  s2_grid <- seq(bounds[1], bounds[2], length.out = grid_size) * var(x)
  log_post <- -(a0 + 1) * log(s2_grid) - b0 / s2_grid -
    (n - 1) / 2 * log(s2_grid) - ss / (2 * s2_grid) +
    dnorm(xbar, m0, sqrt(s0^2 + s2_grid / n), log = TRUE)
  w <- exp(log_post - max(log_post))
  v <- 1 / (1 / s0^2 + n / s2_grid)
  m <- v * (m0 / s0^2 + n * xbar / s2_grid)
  list(sigma2 = s2_grid, w = w, m = m, v = v)
}

draw_unknown_variance <- function(x, m0, s0) {
  grid <- variance_grid(x, m0, s0)
  idx <- sample.int(length(grid$w), n_draws, replace = TRUE, prob = grid$w)
  list(mu = rnorm(n_draws, grid$m[idx], sqrt(grid$v[idx])), sigma2 = grid$sigma2[idx])
}

# Deterministic mixture moments: compare grid resolution and tail coverage.
grid_moments <- function(grid) {
  w <- grid$w / sum(grid$w)
  m <- sum(w * grid$m)
  c(Mean = m, SD = sqrt(sum(w * (grid$v + (grid$m - m)^2))),
    Edge_mass = sum(head(w, 10)) + sum(tail(w, 10)))
}
grid_checks <- do.call(rbind, lapply(c(1, 5), function(i) {
  do.call(rbind, lapply(subtypes, function(g) {
    base <- grid_moments(variance_grid(x2[[g]], scenarios$Prior_mean[i], scenarios$Prior_sd[i]))
    fine <- grid_moments(variance_grid(x2[[g]], scenarios$Prior_mean[i], scenarios$Prior_sd[i], grid_size = 8000L))
    wide <- grid_moments(variance_grid(x2[[g]], scenarios$Prior_mean[i], scenarios$Prior_sd[i], grid_size = 16000L, bounds = c(0.1, 6)))
    data.frame(Scenario = scenarios$Scenario[i], Group = g,
      Base_mean = base["Mean"], Base_sd = base["SD"],
      Fine_mean = fine["Mean"], Fine_sd = fine["SD"],
      Wide_mean = wide["Mean"], Wide_sd = wide["SD"],
      Base_edge_mass = base["Edge_mass"], Wide_edge_mass = wide["Edge_mass"],
      Stable = max(abs(base[1:2] - fine[1:2]), abs(base[1:2] - wide[1:2])) < 0.01 &&
        max(base["Edge_mass"], wide["Edge_mass"]) < 1e-6, row.names = NULL)
  }))
}))
write.csv(grid_checks, file.path(out_dir, "rq2_grid_stability.csv"), row.names = FALSE)
if (!all(grid_checks$Stable)) warning("Grid stability check failed; review bounds/resolution before reporting.")

unknown_rows <- do.call(rbind, lapply(c(1, 5), function(i) {
  ad <- draw_unknown_variance(x2$Adenocarcinoma, scenarios$Prior_mean[i], scenarios$Prior_sd[i])
  sq <- draw_unknown_variance(x2$Squamous, scenarios$Prior_mean[i], scenarios$Prior_sd[i])
  d <- sq$mu - ad$mu
  data.frame(
    Scenario = scenarios$Scenario[i], Variance = "unknown (grid-based Monte Carlo, IG(0.001,0.001))",
    Mean_years = mean(d),
    Lower_95 = unname(quantile(d, 0.025)), Upper_95 = unname(quantile(d, 0.975)),
    P_positive = mean(d > 0), P_over_2_years = mean(d > 2),
    MCSE_mean = sd(d) / sqrt(n_draws), row.names = NULL)
}))

# Sanity check: with a near-flat prior the posterior mean of Delta is the observed difference
stopifnot(abs(unknown_rows$Mean_years[2] - (xbar["Squamous"] - xbar["Adenocarcinoma"])) < 0.05)

rq2_rows <- rbind(fixed_rows, unknown_rows)
write.csv(scenarios, file.path(out_dir, "rq2_priors.csv"), row.names = FALSE)
write.csv(rq2_rows, file.path(out_dir, "rq2_sensitivity.csv"), row.names = FALSE)

png(file.path(out_dir, "rq2_prior_sensitivity.png"), width = 1500, height = 800, res = 150)
par(mar = c(4.5, 14, 3.5, 1), las = 1)
labels2 <- paste(rq2_rows$Scenario, ifelse(rq2_rows$Variance == "fixed (plug-in)", "| fixed var", "| unknown var"))
rows2 <- rev(seq_len(nrow(rq2_rows)))
plot(rq2_rows$Mean_years, rows2, pch = 16, col = "#1C4E68", yaxt = "n", ylab = "",
     xlim = range(0, rq2_rows$Lower_95, rq2_rows$Upper_95), ylim = c(0.5, nrow(rq2_rows) + 0.5),
     xlab = "Squamous - Adenocarcinoma (years)", main = "RQ2: mean age difference under each prior")
axis(2, at = rows2, labels = labels2, cex.axis = 0.75)
segments(rq2_rows$Lower_95, rows2, rq2_rows$Upper_95, rows2, col = "#1C4E68", lwd = 2)
abline(v = 0, lty = 2, col = "#596472")
invisible(dev.off())


# F. One robustness table for both questions ------------------------------

summary_tbl <- rbind(
  data.frame(Question = "RQ1: Current - Never (pp)", Prior = primary1$Prior,
             Estimate = primary1$Mean_pp, Lower_95 = primary1$Lower_95_pp,
             Upper_95 = primary1$Upper_95_pp),
  data.frame(Question = "RQ2: Squamous - Adeno (years)",
             Prior = paste(rq2_rows$Scenario, "|", rq2_rows$Variance),
             Estimate = rq2_rows$Mean_years, Lower_95 = rq2_rows$Lower_95,
             Upper_95 = rq2_rows$Upper_95))
summary_tbl$P_positive <- c(primary1$P_positive, rq2_rows$P_positive)
summary_tbl$Interval_excludes_zero <- summary_tbl$Lower_95 > 0 | summary_tbl$Upper_95 < 0
write.csv(summary_tbl, file.path(out_dir, "part4_summary.csv"), row.names = FALSE)

print(priors1, row.names = FALSE)
print(group_rows, row.names = FALSE)
print(contrast_rows, row.names = FALSE)
print(rq2_rows, row.names = FALSE)
print(summary_tbl, row.names = FALSE)

# G. Prior density plots and all RQ1 contrasts
png(file.path(out_dir, "rq1_prior_distributions.png"), width = 1500, height = 600, res = 150)
par(mfrow = c(1, 2), mar = c(4.5, 4.5, 3, 1))
p <- seq(0.001, 0.999, length.out = 1000)
for (ids in list(1:4, 5:6)) {
  den <- sapply(ids, function(i) dbeta(p, priors1$a[i], priors1$b[i]))
  matplot(p, den, type = "l", lty = 1, lwd = 2, col = prior_cols[ids],
          xlab = "Squamous proportion (p)", ylab = "Prior density",
          main = if (length(ids) == 4) "Weak and mild priors" else "Strong stress-test priors")
  legend("topright", legend = priors1$Prior[ids], col = prior_cols[ids], lwd = 2, bty = "n", cex = 0.8)
}
invisible(dev.off())

png(file.path(out_dir, "rq2_prior_distributions.png"), width = 1500, height = 600, res = 150)
par(mfrow = c(1, 2), mar = c(4.5, 4.5, 3, 1))
ages <- seq(20, 110, length.out = 1000)
den <- sapply(seq_len(nrow(scenarios)), function(i) dnorm(ages, scenarios$Prior_mean[i], scenarios$Prior_sd[i]))
matplot(ages, den, type = "l", lty = 1, lwd = 2, col = prior_cols,
        xlab = "Group mean age (years)", ylab = "Prior density", main = "Normal prior comparison")
legend("topright", legend = paste0("N(", scenarios$Prior_mean, ",", scenarios$Prior_sd, "^2)"),
       col = prior_cols, lwd = 2, bty = "n", cex = 0.7)
ages <- seq(-250, 390, length.out = 1000)
plot(ages, dnorm(ages, 70, 100), type = "l", lwd = 2, col = prior_cols[5],
     xlab = "Group mean age (years)", ylab = "Prior density", main = "Near-flat prior: broad range")
abline(v = c(20, 110), lty = 3, col = "gray")
invisible(dev.off())

png(file.path(out_dir, "rq1_all_contrasts.png"), width = 1800, height = 650, res = 150)
par(mfrow = c(1, 3), mar = c(4.5, 6.5, 3, 1), las = 1)
for (k in unique(contrast_rows$Contrast)) {
  z <- contrast_rows[contrast_rows$Contrast == k, ]
  yy <- rev(seq_len(nrow(z)))
  plot(z$Mean_pp, yy, pch = 16, col = "#145374", yaxt = "n", ylab = "",
       xlim = range(0, z$Lower_95_pp, z$Upper_95_pp), ylim = c(0.5, nrow(z) + 0.5),
       xlab = "Difference (percentage points)", main = k)
  axis(2, at = yy, labels = z$Prior, cex.axis = 0.75)
  segments(z$Lower_95_pp, yy, z$Upper_95_pp, yy, col = "#145374", lwd = 2)
  abline(v = 0, lty = 2, col = "gray")
}
invisible(dev.off())
writeLines(capture.output(sessionInfo()), file.path(out_dir, "session_info.txt"))
