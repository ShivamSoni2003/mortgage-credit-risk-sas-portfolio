
# Mortgage Credit Risk Modeling in SAS

## Project Overview

An end-to-end mortgage credit risk modeling project using the Freddie Mac Single-Family Loan-Level Dataset to estimate the probability of default within 12 months.

This project demonstrates data engineering, statistical modeling, credit risk analysis, model validation, and portfolio risk segmentation using SAS.

## Key Results

| Metric | Result |
|---|---:|
| Original loan population | 150,000 |
| Monthly performance records | 3,182,943 |
| Final modeling population | 119,492 |
| SAS programs | 53 |
| Out-of-time ROC-AUC | 0.8348 |
| Gini coefficient | 0.6696 |
| KS statistic | 0.5564 |
| Defaults captured in highest-risk 20% | 72.86% |

## Dataset

Data was obtained from Freddie Mac's Single-Family Loan-Level Dataset.

| Dataset | Year | Loans |
|---|---|---:|
| Training | 2023 | 49,439 |
| Validation | 2024 | 49,418 |
| Out-of-time testing | 2025 | 20,635 |

## Methodology

1. Data ingestion and validation
2. Data cleaning and preprocessing
3. Construction of a 12-month default target
4. Feature engineering and multicollinearity analysis
5. Baseline logistic regression
6. Enhanced logistic regression
7. Champion-challenger model selection
8. Out-of-time model testing
9. Calibration and risk segmentation

## Out-of-Time Model Performance

| Metric | Baseline | Enhanced with Fallback |
|---|---:|---:|
| ROC-AUC | 0.8226 | 0.8348 |
| Gini | 0.6453 | 0.6696 |
| KS | 0.5378 | 0.5564 |
| Average Precision | 0.0187 | 0.0180 |
| Brier Score | 0.00337682 | 0.00338543 |

![ROC Curve](charts/06_test_roc.png)

The enhanced model was selected as the champion based on validation performance, with the baseline retained as a fallback.

## Portfolio Risk Segmentation

The champion model captured approximately 73% of observed defaults within the highest-risk 20% of the test portfolio.

![Cumulative Gains](charts/08_test_cumulative_gains.png)

## Repository Structure

| Folder | Description |
|---|---|
| [sas](sas/) | 53 SAS programs |
| [data](data/) | Data source documentation |
| [results](results/) | Model evaluation results |
| [charts](charts/) | Model performance visualizations |
| [documentation](documentation/) | Modeling methodology |

## Technical Skills Demonstrated

- SAS Studio
- SAS SQL
- SAS Macro Programming
- Data Cleaning and Validation
- Logistic Regression
- Probability of Default Modeling
- Credit Risk Analysis
- Model Validation
- Champion-Challenger Analysis
- Statistical Performance Evaluation

## Limitations

Despite strong risk-ranking performance, the champion model overestimated aggregate default probabilities on the test portfolio. The relatively small number of default events also limits the precision of performance estimates. Further independent validation and recalibration would be necessary before production deployment.

## Reproducing the Analysis

Obtain the matching Freddie Mac annual sample ZIP files and upload them to your SAS project directory. In SAS Studio, run the following statement first, replacing the placeholder with the actual project directory on the SAS server (not a local Windows Downloads path):

```sas
%let project_dir=/path/to/your/sas/project;
```

The project directory should contain the annual sample ZIP files and be writable for the permanent CREDIT library. Run the 53 numbered scripts in one SAS session in dependency order, preserving temporary WORK datasets between steps.

The source in this repository is a privacy-cleaned copy of the completed project: machine-specific paths are configurable, and a diagnostic formerly using a fixed loan identifier selects sample conflicting records instead. Program 41 was reconstructed from its original output and successfully rerun in SAS Studio. The complete sanitized pipeline has not been independently rerun end to end. Reported figures and charts come from the original completed analysis.

## Author

Shivam Soni

DePaul University | Economics and Mathematics

Interests: Credit Risk Modeling, Quantitative Finance, and Financial Analytics.
