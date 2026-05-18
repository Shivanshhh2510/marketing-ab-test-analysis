# Marketing A/B Test Analysis
### Measuring Ad Effectiveness on Conversion Rates

A statistical analysis of a marketing experiment with 588K users to determine whether showing advertisements drives higher conversion rates compared to a public service announcement (PSA) control group.

Built with **Python** · **SQL** · **Tableau** · **Statistical Testing**

[**View Dashboard on Tableau Public →**](https://public.tableau.com/app/profile/shivansh.mishra7539/viz/MarketingABTestAnalysis/MarketingABTestAnalysis)

---

## The Business Question

A company ran a marketing experiment: one group of users saw product advertisements, another saw generic public service announcements (control). The question: **do ads actually cause more conversions, or would these users have converted anyway?**

## Dataset

**Marketing A/B Testing** (Kaggle) — 588,101 users split into two groups:
- **Ad group**: 564,577 users (saw advertisements)
- **PSA group**: 23,524 users (saw public service announcements — control)

Binary outcome: converted (True/False). Additional features: total ads seen, most active day, most active hour.

## Dashboard Preview

### Full Dashboard
<img width="1911" height="1066" alt="image" src="https://github.com/user-attachments/assets/1eb6651f-e925-4ae9-85c8-241273aaf468" />

### Ad vs Control: Conversion Rate
<img width="553" height="783" alt="image" src="https://github.com/user-attachments/assets/f3373263-b5c8-4331-9d83-6742a0c93d7a" />

### Conversion Rate by Day of Week
<img width="1038" height="783" alt="image" src="https://github.com/user-attachments/assets/c88bd999-437c-4d2c-8410-0da9e2f3ded2" />

### Conversion Rate by Ad Exposure
<img width="578" height="785" alt="image" src="https://github.com/user-attachments/assets/e858c679-7873-4f8a-b64d-485eafa83e2a" />

## Project Structure

```
├── 02_ab_test_analysis.ipynb           # Python — EDA, statistical testing, visualizations
├── ab_test_queries.sql                 # MySQL — 20+ analytical queries
├── AB_Test_Recommendations_Memo.pdf    # 1-page business recommendations
├── screenshots/                        # Dashboard screenshots
├── data/
│   └── ab_test_cleaned.csv             # Cleaned dataset (588K rows)
└── README.md
```

## Key Results

| Metric | Value |
|--------|-------|
| Ad Group Conversion Rate | 2.55% |
| PSA Group Conversion Rate | 1.79% |
| Absolute Lift | +0.77 percentage points |
| Relative Lift | +43.1% |
| Z-statistic | 7.37 |
| P-value | < 0.0001 |
| 95% CI for Difference | [0.60%, 0.94%] |
| Cohen's h (Effect Size) | 0.053 (Small) |
| Chi-square | 54.01 (p < 0.0001) |

**Verdict**: Ads produce a statistically significant lift in conversions. However, the effect size is small — the practical impact depends on whether the incremental revenue from a 0.77pp lift justifies the ad spend.

## Analysis Layers

### Layer 1: Python (EDA + Statistical Testing)

Notebook: `02_ab_test_analysis.ipynb`

- **Experiment Validation**: Verified group comparability (similar ad exposure, day distribution)
- **EDA**: Conversion rates by group, day of week, hour, ad exposure level
- **Z-test for Proportions**: One-tailed test confirming ads outperform control (p < 0.0001)
- **Chi-square Test**: Independence test as a sanity check — confirms the z-test
- **Confidence Interval**: 95% CI for the true difference: [0.60%, 0.94%]
- **Effect Size**: Cohen's h = 0.053 (small), highlighting the gap between statistical and practical significance
- **Power Analysis**: Confirmed the test had sufficient sample size for reliable detection
- **Segmented Analysis**: Lift broken down by day, time of day, and exposure level

### Layer 2: SQL Analysis (MySQL)

File: `ab_test_queries.sql` — 20+ queries covering:

- Experiment validation (group balance, exposure comparability)
- Conversion rates by day, hour, and time bucket with CASE WHEN aggregations
- Ad exposure analysis with percentile calculations using PERCENT_RANK() window functions
- Cumulative conversion by exposure using CTEs and SUM() OVER() window functions
- Segmented lift analysis (relative lift by day, heavy vs light user breakdown)

### Layer 3: Tableau Dashboard

- **Ad vs Control Conversion Rate**: Side-by-side bar chart showing 2.55% vs 1.79%
- **Conversion by Day of Week**: Grouped bars revealing Monday/Tuesday as peak conversion days
- **Conversion by Ad Exposure**: Progressive bar chart showing conversion scaling with exposure (0.33% at 1-10 ads → 17.68% at 101-200 ads)

### Layer 4: Business Recommendations

1-page memo with prioritized, data-backed recommendations covering ad budget allocation, day/time optimization, creative testing, and exposure frequency investigation.

## Statistical Methodology

| Test | Purpose | Result |
|------|---------|--------|
| **Z-test (proportions)** | Primary test — is ad conversion rate > PSA rate? | z = 7.37, p < 0.0001 |
| **Chi-square** | Independence check — are conversion and group related? | χ² = 54.01, p < 0.0001 |
| **95% Confidence Interval** | Range of true difference | [0.60%, 0.94%] |
| **Cohen's h** | Practical significance / effect size | 0.053 (small) |
| **Power Analysis** | Was the sample large enough? | Yes — well-powered |

## Key Insight: Statistical vs Practical Significance

This project deliberately highlights that **statistical significance ≠ business significance**. With 588K users, even tiny differences become detectable. The 43% relative lift sounds impressive, but the absolute lift is only 0.77 percentage points. The business decision depends on:

- Cost per ad impression vs revenue per conversion
- Whether high-exposure users convert because of ads or because they're inherently more engaged (correlation ≠ causation)
- Opportunity cost of ad budget that could be spent elsewhere

## Tools & Skills Demonstrated

| Tool | Usage |
|------|-------|
| **Python (Pandas, SciPy, Statsmodels)** | Data cleaning, EDA, hypothesis testing, power analysis |
| **MySQL** | CTEs, window functions (PERCENT_RANK, SUM OVER), CASE WHEN aggregations |
| **Tableau** | Multi-chart dashboard, grouped bar charts, calculated fields |
| **Statistics** | Z-test, chi-square, confidence intervals, effect size, power analysis |

## How to Use

1. **Notebook**: Open `02_ab_test_analysis.ipynb` in Google Colab or Jupyter
2. **SQL**: Import `ab_test_cleaned.csv` into MySQL, then run `ab_test_queries.sql`
3. **Dashboard**: [View on Tableau Public](https://public.tableau.com/app/profile/shivansh.mishra7539/viz/MarketingABTestAnalysis/MarketingABTestAnalysis)
4. **Memo**: View `AB_Test_Recommendations_Memo.pdf` for the strategic summary

---

*Built as a portfolio project demonstrating statistical rigor in experiment analysis — from hypothesis formulation to business recommendation.*
