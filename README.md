# Dartmouth Facebook100 Network Analysis

This repository contains the R code and results for the **historical
Dartmouth Facebook100 portion** of our paper, *Exploring the Dartmouth Social
Network: From Friendship to Visibility*.

The full paper compares two networks:

1. the Dartmouth Facebook network recorded in September 2005; and
2. a contemporary Dartmouth Class of 2027 Instagram network.

This repository covers **only the first analysis**. It reproduces the
Facebook100 data cleaning, descriptive statistics, assortativity analysis,
class-year visualization, Louvain community analysis, and within-year ERGMs.
It does not contain the Instagram data, NLP features, or “say hi”
machine-learning model used in the second half of the paper.

## Main results

After restricting the Dartmouth Facebook network to student users and keeping
the largest connected component, the analytic network contains **4,705
students** and **176,665 friendship ties**.

The analysis shows that:

- class year is the strongest source of assortative mixing in the full
  network, with an assortativity value of **0.611**;
- residence is the second-strongest measured source of assortativity, at
  **0.126**;
- the four main undergraduate cohorts—2006, 2007, 2008, and 2009—contain
  **3,791 students**;
- Louvain communities detected from friendship ties alone closely align with
  class year; and
- within each class year, shared residence is the strongest predictor of a
  Facebook friendship tie in the ERGMs.

## Figures reproduced from the paper

### Attribute assortativity

![Assortativity by student attribute](output/figures/figure_01_assortativity.png)

### Main undergraduate network

![Force-directed Dartmouth network colored by class year](output/figures/figure_02_main_years_network.png)

### Louvain communities by class year

![Class-year composition of Louvain communities](output/figures/figure_03_community_year_heatmap.png)

## Repository structure

```text
.
├── analysis/
│   ├── 00_run_all.R
│   ├── 01_prepare_network.R
│   ├── 02_descriptive_analysis.R
│   ├── 03_assortativity.R
│   ├── 04_main_years_network.R
│   ├── 05_community_analysis.R
│   └── 06_ergm_analysis.R
├── R/
│   ├── setup.R
│   └── functions/
├── data/
│   ├── raw/
│   └── processed/
├── output/
│   ├── figures/
│   └── tables/
└── DartmouthFacebook100.Rproj
```

The numbered scripts in `analysis/` follow the order of the paper. Reusable
functions are separated by purpose under `R/functions/`, so the main scripts
remain short and readable.

## Running the analysis

Open `DartmouthFacebook100.Rproj` in RStudio. Install the required packages if
they are not already available:

```r
install.packages(c(
  "dplyr", "ergm", "forcats", "ggplot2", "igraph", "intergraph",
  "network", "purrr", "R.matlab", "readr", "scales", "stringr",
  "tibble", "tidyr"
))
```

Run the complete Facebook100 analysis from the project root:

```r
source("analysis/00_run_all.R")
```

The individual numbered scripts can also be run in order. Generated figures
are written to `output/figures/` and result tables to `output/tables/`.

## Analysis workflow

| Script | Purpose | Paper output |
|---|---|---|
| `01_prepare_network.R` | Read the MATLAB data, retain students, and keep the largest component | Cleaned analytic sample |
| `02_descriptive_analysis.R` | Summarize the network, missingness, and cohort composition | Table 1 inputs |
| `03_assortativity.R` | Calculate nominal assortativity for five student attributes | Figure 1 |
| `04_main_years_network.R` | Build and plot the four-cohort network | Figure 2 |
| `05_community_analysis.R` | Detect Louvain communities and compare them with class year | Figure 3 |
| `06_ergm_analysis.R` | Fit separate residence, major, and gender nodematch ERGMs by class year | Table 5 |

All file paths are relative to the R project, and randomized steps use seed
`123`. The force-directed layout is cached in `data/processed/` after the first
run so that the network figure can be recreated consistently.

## Data source

`data/raw/Dartmouth6.mat` comes from the Facebook100 dataset introduced in:

Traud, A. L., Mucha, P. J., and Porter, M. A. (2012). “Social structure of
Facebook networks.” *Physica A: Statistical Mechanics and its Applications*,
391(16), 4165–4180. https://doi.org/10.1016/j.physa.2011.12.021

The MATLAB file contains the Dartmouth adjacency matrix and anonymized
categorical node attributes. Attribute value zero denotes missingness. The
cleaning script converts those values to `NA`, selects student status code `1`,
and retains the largest connected student component.

The dataset should be interpreted as a historical online friendship network,
not a direct measurement of offline friendship. It represents Facebook ties
as they existed in September 2005.
