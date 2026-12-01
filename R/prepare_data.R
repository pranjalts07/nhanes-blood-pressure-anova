# Builds data/nhanes_adult_bp.csv from the NHANES R package (2009-2012 survey years).
# Run once: install.packages("NHANES") first if needed.

library(NHANES)
data(NHANES)

# adults aged 20 and older with an average systolic blood pressure reading
adults <- subset(NHANES, Age >= 20 & !is.na(BPSysAve))
cat("adult rows with a BP reading:", nrow(adults), "\n")
cat("adult rows removed for missing BP:", sum(NHANES$Age >= 20 & is.na(NHANES$BPSysAve)), "\n")

# the package data is a resample, so one person can appear more than once
cat("repeated rows of the same person removed:", sum(duplicated(adults$ID)), "\n")
adults <- adults[!duplicated(adults$ID), ]

# age groups built from Age, because NHANES leaves AgeDecade blank for ages 80+
# (Age is top-coded at 80, so the 70+ group includes everyone 70 and older)
age_group <- cut(adults$Age, breaks = c(19, 29, 39, 49, 59, 69, Inf),
                 labels = c("20-29", "30-39", "40-49", "50-59", "60-69", "70+"))

bp <- data.frame(ID = adults$ID,
                 SurveyYr = adults$SurveyYr,
                 BP = adults$BPSysAve,
                 Sex = adults$Gender,
                 Age = as.character(age_group))
cat("final rows:", nrow(bp), "\n")
print(table(bp$Sex, bp$Age))

write.csv(bp, "data/nhanes_adult_bp.csv", row.names = FALSE)
