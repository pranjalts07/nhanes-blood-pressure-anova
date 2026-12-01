# Builds the README figures from data/nhanes_adult_bp.csv.
# Uses the same final model as report/nhanes_bp_anova.qmd.

library(car)
library(emmeans)

dat <- read.csv("data/nhanes_adult_bp.csv")
dat <- within(dat, {Sex = factor(Sex); Age = factor(Age)})
options(contrasts = c("contr.sum", "contr.poly"))

fit <- aov(BP ~ Sex * Age, data = dat)
ptf <- powerTransform(BP ~ Sex * Age, data = dat)
dat$BP_new <- bcPower(dat$BP, ptf$roundlam)
newfit <- aov(BP_new ~ Sex * Age, data = dat)

# estimated medians (mm Hg) with 95% CIs, back-transformed from the final model
ci <- as.data.frame(confint(emmeans(newfit, ~ Sex | Age)))
ci$median <- 1 / (1 - ci$emmean)
ci$lower <- 1 / (1 - ci$lower.CL)
ci$upper <- 1 / (1 - ci$upper.CL)

# figure 1: the main result
png("figures/median_bp_by_age_sex.png", width = 1600, height = 1000, res = 200)
par(mar = c(4.5, 4.5, 3, 1))
x <- seq_along(levels(dat$Age))
f <- ci[ci$Sex == "female", ]
m <- ci[ci$Sex == "male", ]
plot(x, f$median, type = "n", xaxt = "n", ylim = range(ci$lower, ci$upper),
     xlab = "Age group", ylab = "Estimated median systolic BP (mm Hg)",
     main = "Men start higher, women catch up and pass them after 70")
axis(1, at = x, labels = levels(dat$Age))
arrows(x - 0.05, f$lower, x - 0.05, f$upper, angle = 90, code = 3, length = 0.04, col = "red")
arrows(x + 0.05, m$lower, x + 0.05, m$upper, angle = 90, code = 3, length = 0.04, col = "black")
lines(x - 0.05, f$median, type = "b", pch = 17, col = "red", lwd = 2)
lines(x + 0.05, m$median, type = "b", pch = 19, col = "black", lwd = 2)
legend("topleft", legend = c("Women", "Men"), col = c("red", "black"),
       pch = c(17, 19), lwd = 2, bty = "n")
dev.off()

# figure 2: residuals vs fitted before and after Box-Cox
png("figures/diagnostics_before_after_boxcox.png", width = 1800, height = 800, res = 200)
par(mfrow = c(1, 2), mar = c(4.5, 4.5, 3, 1))
plot(fitted(fit), resid(fit), pch = 20, col = rgb(0, 0, 0, 0.25),
     xlab = "Fitted values", ylab = "Residuals", main = "Original scale (mm Hg)")
abline(h = 0, lty = 2, col = "red")
plot(fitted(newfit), resid(newfit), pch = 20, col = rgb(0, 0, 0, 0.25),
     xlab = "Fitted values", ylab = "Residuals", main = "Box-Cox scale (power -1)")
abline(h = 0, lty = 2, col = "red")
dev.off()
