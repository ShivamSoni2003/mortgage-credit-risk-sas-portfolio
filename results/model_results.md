# Model evaluation results

This report summarizes the aggregate SAS results for the Freddie Mac 12-month mortgage default prediction project. The baseline logistic regression is the challenger; enhanced logistic regression with baseline fallback is the champion, selected on 2024 validation before the 2025 test evaluation.

## 1. Modeling population

| Cohort | Purpose | Loans | Defaults | Nondefaults | Default rate |
|---|---|---:|---:|---:|---:|
| 2023 | Training | 49,439 | 313 | 49,126 | 0.6331% |
| 2024 | Validation | 49,418 | 287 | 49,131 | 0.5808% |
| 2025 | Out-of-time testing | 20,635 | 70 | 20,565 | 0.3392% |
| Total | | 119,492 | 670 | 118,822 | 0.5607% |

Of 150,000 original sample loans, 119,492 had resolved, usable outcomes. The 2025 test cohort is the eligible subset with sufficient follow-up or a resolved outcome, given the June 2026 performance cutoff. It is not the full 2025 sample.

## 2. Validation performance (2024)

| Metric | Baseline | Enhanced + fallback |
|---|---:|---:|
| ROC-AUC | 0.8255 | 0.8297 |
| Gini | 0.6510 | 0.6594 |
| KS | 0.5380 | 0.5371 |
| Average precision | 0.0324 | 0.0332 |
| AP lift over event rate | 5.58 | 5.72 |
| Maximum F1 | 0.0868 | 0.0840 |
| Observed default rate | 0.5808% | 0.5808% |
| Mean predicted PD | 0.6222% | 0.6460% |
| Expected defaults | 307.50 | 319.25 |
| Observed/expected defaults | 0.9333 | 0.8990 |
| Brier score | 0.00569264 | 0.00569089 |
| Log loss | 0.03118614 | 0.03106600 |
| Top decile default capture | 46.34% | 46.69% |
| Top decile lift | 4.6349 | 4.6697 |

The enhanced model improved validation AUC, average precision, Brier score, log loss and top-decile lift slightly. The baseline retained better portfolio-level calibration, KS and maximum F1. Two validation loans required baseline fallback due to unseen categorical levels; the resulting scoring coverage was 100%.

[Validation ROC](../charts/01_validation_roc.png) · [Precision-recall](../charts/02_validation_precision_recall.png) · [Calibration](../charts/03_validation_calibration.png) · [Gains](../charts/04_validation_cumulative_gains.png) · [Lift](../charts/05_validation_cumulative_lift.png)

## 3. Out-of-time test performance (2025)

| Metric | Baseline | Enhanced + fallback |
|---|---:|---:|
| ROC-AUC | 0.822646 | 0.834778 |
| Gini | 0.645292 | 0.669555 |
| KS | 0.537828 | 0.556441 |
| Average precision | 0.018721 | 0.017989 |
| AP lift over event rate | 5.52 | 5.30 |
| Actual defaults | 70 | 70 |
| Observed default rate | 0.3392% | 0.3392% |
| Mean predicted PD | 0.5483% | 0.5782% |
| Expected defaults | 113.15 | 119.31 |
| Observed/expected defaults | 0.6187 | 0.5867 |
| Brier score | 0.00337682 | 0.00338543 |

The champion achieved higher out-of-time AUC and KS, while the baseline had slightly better average precision and Brier score. Both models overpredicted aggregate default risk. The champion expected about 119 defaults versus 70 observed. All 20,635 test loans received enhanced predictions without fallback.

![Out-of-time ROC comparison](../charts/06_test_roc.png)

## 4. Classification with frozen validation thresholds

Each model's maximum-F1 threshold was determined on validation and then applied unchanged to the test set. Thresholds below are displayed rounded; SAS used the stored values.

| Metric | Baseline | Enhanced + fallback |
|---|---:|---:|
| PD threshold | 4.791694% | 5.498650% |
| True positives | 5 | 6 |
| False positives | 139 | 133 |
| True negatives | 20,426 | 20,432 |
| False negatives | 65 | 64 |
| Precision | 3.4722% | 4.3165% |
| Recall | 7.1429% | 8.5714% |
| F1 | 4.6729% | 5.7416% |

The champion identified only 6 of 70 defaults at this threshold. High overall accuracy is not evidence of effective classification in this rare-event portfolio.

## 5. Champion risk ranking (2025)

| Highest-risk share (approx.) | Loans reviewed | Defaults captured | Default capture | Cumulative lift |
|---|---:|---:|---:|---:|
| 10% | 2,063 | 31 | 44.2857% | 4.4296 |
| 20% | 4,127 | 51 | 72.8571% | 3.6429 |
| 30% | 6,190 | 58 | 82.8571% | 2.7621 |
| 40% | 8,254 | 64 | 91.4286% | 2.2857 |
| 50% | 10,318 | 66 | 94.2857% | 1.8856 |

The highest-risk decile had an observed default rate of 1.5027%, compared with 0.3392% across the test portfolio. Ranking concentrated default events in a smaller subset of loans, despite the poor recall of the fixed binary threshold.

![Out-of-time cumulative gains](../charts/08_test_cumulative_gains.png)

[Risk decile calibration](../charts/07_test_risk_decile_calibration.png) · [Cumulative lift](../charts/09_test_cumulative_lift.png)

## 6. Limitations and interpretation

- Only 70 default events occurred in the test sample; metric estimates have sampling uncertainty.
- The eligible 2025 subset is smaller and has a lower observed event rate than 2024.
- The champion has useful risk-ranking performance but is not well calibrated to the test portfolio's aggregate default rate.
- The fixed maximum-F1 threshold misses most defaults. It is not an approval or denial policy.
- Deciles are relative within-sample rankings, not fixed probability bands for future portfolios.
- This is a retrospective educational study, not a production-validated lending model.

## SAS output provenance

Aggregate population and classification figures come from the saved project summary and classification outputs (programs 51 and 53), as recorded in the project handover. Discrimination, precision-recall, calibration and lift metrics were checked against the original HTML exports for programs 43–46, 50 and 52. Displayed values retain the original SAS rounding where applicable. No individual loan records or loan identifiers are included.
