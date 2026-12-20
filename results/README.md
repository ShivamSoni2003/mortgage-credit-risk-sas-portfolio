# Model Performance Results

## 2025 Out-of-Sample Testing

Both models were evaluated on 20,635 mortgage loans, including 70 observed defaults.

| Metric | Baseline | Enhanced with Fallback |
|---|---:|---:|
| ROC-AUC | 0.8226 | 0.8348 |
| Gini Coefficient | 0.6453 | 0.6696 |
| KS Statistic | 0.5378 | 0.5564 |
| Average Precision | 0.0187 | 0.0180 |
| Brier Score | 0.003377 | 0.003385 |

## Key Findings

- The enhanced model demonstrated stronger risk discrimination.
- The highest-risk 10% of loans captured 44.29% of observed defaults.
- The highest-risk 20% captured 72.86% of observed defaults.
- The enhanced model overestimated portfolio default risk, indicating a need for further calibration.

These results demonstrate risk-ranking capability, rather than production-ready lending performance.
