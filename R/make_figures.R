# Builds the README figures from data/nhanes_adult_bp.csv.
# Uses the same final model as src/nhanes_bp_anova.qmd.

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

# figure 1: the main result, estimated medians by age group for each sex
png("figures/median_bp_by_age_sex.png", width = 1600, height = 1000, res = 200)
with(ci, interaction.plot(x.factor = Age, trace.factor = Sex, response = median,
                          type = "b", col = c("black", "red"), pch = c(19, 17),
                          xlab = "Age group", ylab = "Estimated median systolic BP (mm Hg)"))
dev.off()

# figure 2: residuals vs fitted before and after Box-Cox
png("figures/diagnostics_before_after_boxcox.png", width = 1800, height = 800, res = 200)
par(mfrow = c(1, 2))
plot(fit, 1)
plot(newfit, 1)
dev.off()
