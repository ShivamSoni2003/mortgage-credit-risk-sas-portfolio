# Model Development Methodology

## Objective

Estimate the probability of mortgage default within
the first 12 scheduled payment months.

## Data Preparation

- Imported Freddie Mac origination and performance data.
- Cleaned numerical and categorical variables.
- Validated loan histories and observation windows.
- Identified defaults and validated early prepayments.
- Excluded unresolved loan outcomes.

## Feature Engineering

Missing numerical values were imputed using
training-set medians. Multicollinearity was assessed
using correlation analysis and variance inflation
factors. LTV was excluded because of its high
correlation with CLTV.

## Model Development

### Baseline Logistic Regression

Predictors included:

- Credit score
- Debt-to-income ratio
- Combined loan-to-value ratio
- Original unpaid principal balance
- Interest rate
- Loan term
- Number of borrowers

### Enhanced Logistic Regression

The enhanced model incorporated additional
categorical predictors, including occupancy status,
loan purpose, property type, first-time homebuyer
status, mortgage channel and eligibility group.

## Model Selection

The enhanced model was selected as the champion
using 2024 validation results. The baseline model
was retained as the challenger and fallback model.

## Model Evaluation

- ROC-AUC and Gini coefficient
- Kolmogorov-Smirnov statistic
- Average precision
- Brier score and calibration
- Confusion matrices
- Cumulative gains and lift

Final evaluation was conducted on the eligible
2025 out-of-time test population.

## Limitations

The dataset contains relatively few default events.
The champion demonstrated effective risk ranking
but overestimated aggregate default probabilities
on the test population.

Further validation and recalibration would be
required before production deployment.
