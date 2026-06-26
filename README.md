# Early Years Provision — England Local Authority Analysis

R pipeline analysing ONS mid-year population data for English local authorities (ages 0–5). The workflow moves from data cleaning through exploratory analysis, regression, clustering, hypothesis testing, and classification of councils with  early-years populations relative to births and internal migration.

## Data requirements

### Core ONS Dataset (Selected Files)
Ensure the following three required files from the assigned ONS dataset in the `data/` directory before running the scripts:

| File | Description |
|------|-------------|
| `MYEB1_detailed_population_estimates_series_UK_(2020_geog20).csv` | MYEB1 — UK population estimates |
| `MYEB2_detailed_components_of_change_series_EW_(2020_geog20).csv` | MYEB2 — England & Wales births and internal migration |
| `MYEB3_summary_components_of_change_series_UK_(2020_geog20).csv` | MYEB3 — UK summary migration series |

### Supporting Files (For Mapping & Region Alignment)
The pipeline utilizes these supplementary files to facilitate geographic mapping and regional lookups (Also in the data folder):

| File | Description |
|------|-------------|
| `UK_LA_Region_Lookup.csv` | Local authority names and regions |
| `LAD_DEC_2020_UK_BGC.shp` (+ `.shx`, `.dbf`, `.prj`) | LAD boundaries for residual heatmap mapping |

**Generated file:** `01_data_cleaning.R` builds `data/england_data.csv` (~314 English LAs, one row per authority). Scripts 02–06 read this file.
## Project structure

```
R_assignment_earlyyearsprovision/
├── data/                 # Raw ONS inputs + england_data.csv
├── outputs/              # PNG figures and CSV summaries (created by scripts)
├── scripts/
│   ├── 01_data_cleaning.R
│   ├── 02_Exploratory_data_analysis.R
│   ├── 03_regression.R
│   ├── 04_clustering.R
│   ├── 05_hypothesis_testing.R
│   └── 06_classification.R
└── README.md
```

## Dependencies

Built with **R** (4.x recommended). Paths use the [`here`](https://CRAN.R-project.org/package=here) package from the project root.

### Install packages

```r
install.packages(c(
  "tidyverse", "here", "psych", "cluster", "scales",
  "car", "sf","caret", "pROC", "class", "rpart", "gridExtra"
))
```

`ggplot2`, `dplyr`, `tidyr`, and `stringr` are installed via **tidyverse**. **grid** is base R (used with `gridExtra` for the confusion-matrix table image).

See `requirements.txt` for the canonical list. **sf** may need system libraries on Linux; Windows/macOS usually install from CRAN binaries.

## Execution order

Run scripts **in sequence** from the project root (or open the `.Rproj` and source each file). Later steps depend on `data/england_data.csv` and files in `outputs/`.

| Script | Purpose |
|--------|---------|
| **01_data_cleaning.R** | Standardise ONS column names; filter ages 0–5; aggregate to LA level; `inner_join` on `ladcode20` to keep complete English profiles; `replace_na(0)` on numeric fields; write `england_data.csv`. |
| **02_Exploratory_data_analysis.R** | Descriptive statistics (`psych::describe`); histogram, births boxplot, benchmark violin, births–population scatter; 2015→2020 population change summaries. |
| **03_regression.R** | Pearson correlations; simple and multiple linear regression (H2/H3); VIF; residual analysis; residuals vs fitted plot; choropleth of regression residuals. |
| **04_clustering.R** | Scale `births_2020` and cumulative migration; elbow and silhouette plots; k-means (`k = 4`); cluster scatter and profile CSV. |
| **05_hypothesis_testing.R** | Median split on births (high/low); boxplot and Q–Q plots; Shapiro–Wilk; Wilcoxon rank-sum test on `population_2020` (H1). |
| **06_classification.R** | Label top 25% of multiple-regression residuals as stressed; train logistic regression, decision tree, and KNN; ROC, accuracy bar chart, confusion-matrix table image. |

## Outputs

Figures (PNG) and tables (CSV) are written to `outputs/` when each script runs.

| Output | Script |
|--------|--------|
| `data/england_data.csv` | 01 |
| `02_population_distribution_histogram.png` | 02 |
| `02_england_births_2020_boxplot.png` | 02 |
| `03_eda_population_benchmark_display_violin.png` | 02 |
| `02_England_births_vs_population.png` | 02 |
| `03_england_residual_plot.png` | 03 |
| `03_england_heatmap.png` | 03 |
| `04a_elbow_plot.png`, `04b_silhouette_plot.png` | 04 |
| `04_england_clusters.png` | 04 |
| `04_england_cluster_profile.csv` | 04 |
| `05_england_hypothesis_boxplot.png` | 05 |
| `05_england_hypothesis_qq_population.png` | 05 |
| `06_england_roc_comparison.png` | 06 |
| `06_england_accuracy_comparison.png` | 06 |
| `06_england_confusion_matrix_table.png` | 06 |

Create the folder if needed: `dir.create("outputs", showWarnings = FALSE)`.

## Tableau Dashboard

A Tableau dashboard was built to visualise the key findings interactively, combining a choropleth map, KPI cards, and a bar chart of the most stressed authorities.

![Service Stress Dashboard](data/Service%20Stress%20Dashboard.png)

### Dashboard components

| Panel | Description |
|-------|-------------|
| Choropleth map | Each of the 314 English LAs coloured by stress category derived from multiple regression residuals |
| Stressed LAs (79) | Count of LAs in the top 25% of positive residuals |
| LAs that grew (51) | Count of LAs whose 0–5 population increased 2015–2020 |
| Median pop 0–5 (9,088) | Median early-years population across all English LAs |
| Median births 2020 (1,365) | Median annual birth volume per LA |
| Top 9 Most Stressed LAs | Bar chart of highest positive residuals — Havering leads at +1,263 children above prediction |

### Stress categories

| Category | Residual threshold |
|----------|--------------------|
| Very Stressed | > 500 |
| Stressed | 100 – 500 |
| Neutral | −100 to 100 |
| Under-predicted | −500 to −100 |
| Significantly Under-predicted | < −500 |

## Reproducibility notes

- Use `set.seed(123)` where stated (clustering, train–test split).
- Run each script in a **fresh R session** or source the full file to avoid overwriting `df` between steps.
- Hypothesis tests: H1 in `05_hypothesis_testing.R`; H2 and H3 in `03_regression.R`.

## Data source

Office for National Statistics (ONS) Mid-Year Estimates and Components of Change (2020 geography). Subject to ONS terms of use and citation requirements.
