# nhanes-blood-pressure-anova

**How the blood pressure gap between men and women changes with age.** A two-way factorial ANOVA on 4,460 US adults from the CDC's National Health and Nutrition Examination Survey (NHANES, 2009-2012).

[![analysis](https://github.com/pranjalts07/nhanes-blood-pressure-anova/actions/workflows/analysis.yml/badge.svg)](https://github.com/pranjalts07/nhanes-blood-pressure-anova/actions/workflows/analysis.yml)
![R](https://img.shields.io/badge/R-4.5-276dc3)
![car](https://img.shields.io/badge/car-3.1-c9463d)
![emmeans](https://img.shields.io/badge/emmeans-2.0-5a9e1b)
![Quarto](https://img.shields.io/badge/Quarto-source-75aadb)
![Data](https://img.shields.io/badge/data-NHANES%202009--2012-6f42c1)
[![License](https://img.shields.io/badge/License-MIT-c9a227)](LICENSE)

<p align="center">
  <a href="https://github.com/pranjalts07/nhanes-blood-pressure-anova/stargazers">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="assets/star-dark.svg">
      <img src="assets/star-light.svg" alt="Please star the repo" width="400">
    </picture>
  </a>
</p>

Men in their 20s have systolic blood pressure about 9 mm Hg higher than women. The gap shrinks with every decade, disappears in the 60s, and reverses at 70 and older, where women are about 4 mm Hg higher. Women's blood pressure climbs faster with age.

| Age group | Women (est. median, mm Hg) | Men (est. median, mm Hg) | Men minus women | Holm-adjusted p* |
|---|---|---|---|---|
| 20-29 | 107.4 | 116.5 | +9.1 | < 0.0001 |
| 30-39 | 109.9 | 118.4 | +8.6 | < 0.0001 |
| 40-49 | 113.5 | 119.8 | +6.4 | < 0.0001 |
| 50-59 | 119.8 | 123.5 | +3.7 | 0.002 |
| 60-69 | 125.0 | 125.3 | +0.4 | 0.775 |
| 70+ | 133.8 | 129.9 | -3.9 | 0.011 |

*Tests on the Box-Cox (inverse) scale. Medians are the model estimates back-transformed to mm Hg.

![Estimated median systolic blood pressure by age group for women and men](figures/median_bp_by_age_sex.png)

## Question
Is systolic blood pressure associated with sex and age group, and does the pattern across age groups differ between men and women?

## Data
- **Source:** NHANES 2009-2012, National Center for Health Statistics, CDC (https://www.cdc.gov/nchs/nhanes/index.html), via the `NHANES` R package (Pruim).
- **Unit:** one adult participant (age 20 and older).
- **Response:** `BP`, average systolic blood pressure (mm Hg), `BPSysAve` in NHANES.
- **Factors:** `Sex` (female, male) and `Age` group (20-29, 30-39, 40-49, 50-59, 60-69, 70+), built from `Age` because NHANES leaves its decade variable blank for ages 80+.
- **Cleaning:** 264 adult rows with no BP reading removed; 2,511 repeated rows of the same person removed (the package data is a resample), giving 4,460 independent adults. Every Sex x Age cell has 274 to 427 people.

## Method
- Two-way fixed-effects factorial ANOVA with sum-to-zero contrasts; Type III tests because cell sizes are unequal, Type II shown for model selection.
- Diagnostics: residual plots, histogram, Shapiro-Wilk, Levene. Spread grows with age, so a Box-Cox transformation was fitted (estimated power -0.92, rounded to -1). It improved the diagnostics substantially (Levene F from 28.6 to 10.3, Shapiro W from 0.961 to 0.991), so the final tests use the transformed model and estimates are back-transformed to medians in mm Hg.
Residuals vs fitted values for the original model (left) and the Box-Cox model (right): the spread grows with fitted BP on the original scale and is much more even after the transformation.

![Residuals vs fitted values before and after the Box-Cox transformation](figures/diagnostics_before_after_boxcox.png)

- Follow-up: `emmeans` simple effects of sex within each age group (Holm adjustment across the 6 age groups) and pairwise age-group comparisons within each sex (Tukey).

## Key results
Final model (Box-Cox scale), Type III:

| Term | F | p | Partial eta-squared |
|---|---|---|---|
| Sex | 108.6 | < 2.2e-16 | 0.024 |
| Age | 183.1 | < 2.2e-16 | 0.171 |
| Sex x Age | 24.1 | < 2.2e-16 | 0.026 |

On the original scale the interaction is also significant (F = 18.2, p < 2.2e-16).

## Limitations
Observational survey data: results describe associations, not causes. The package data does not use the NHANES survey weights, so estimates are not nationally weighted. Ages 80 and above are recorded as 80, so the 70+ group cannot be split further. The transformation improves but does not fully fix unequal variance.

## Reproduce
```r
install.packages(c("NHANES", "car", "emmeans"))
source("R/prepare_data.R")   # writes data/nhanes_adult_bp.csv
source("R/make_figures.R")   # writes figures/*.png
```
Then render `src/nhanes_bp_anova.qmd` with Quarto (RStudio: Render).

## Files
```
data/nhanes_adult_bp.csv           cleaned analysis data (4,460 rows)
R/prepare_data.R                   builds the CSV from the NHANES package
R/make_figures.R                   builds the README figures
figures/                           README figures
src/nhanes_bp_anova.qmd         full analysis
src/nhanes_bp_anova.pdf         rendered output
```

## License
Code: MIT. Data: NHANES public-use data from CDC/NCHS.
