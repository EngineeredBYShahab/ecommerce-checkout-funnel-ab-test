# E-Commerce Checkout Funnel and A/B Test Analysis

## Business Problem and Objective
An online store noticed that a large share of shoppers were leaving the site after starting the checkout process. To fix this, the product team built a simpler checkout flow (Treatment) and tested it against the existing checkout flow (Control) in a 50/50 split test across 50,000 user events.

The goals of this project were to:
* Measure how many users move through each step of the shopping funnel (`Landing Page` -> `Product View` -> `Add to Cart` -> `Checkout Started` -> `Payment Completed`).
* Check whether the new checkout flow improves the **Checkout Conversion Rate** in a statistically reliable way.
* Make sure the **Average Order Value (AOV)** stays steady so higher conversions do not come from smaller order sizes.

---

## Project Workflow (Jira and Confluence)
I managed this analysis using a standard task board in Jira (`CFA-1` through `CFA-7`) and kept project notes in Confluence:
* **Project Charter (`CFA-1`):** Defined the five funnel steps, main conversion metric, and order value guardrail before writing any queries.
* **Data Dictionary (`CFA-2`):** Listed all table columns, data types, and basic checks for the 50,000-row dataset.
* **Duplicate Event Fix (`CFA-7`):** Found duplicate session events on Mobile and handled them in SQL using `COUNT(DISTINCT user_id)`.

### Jira Board
![Jira Board](agile_docs/jira_board_completed.png)

### Confluence Documentation

| Page 1: Project Charter | Page 2: Data Dictionary | Page 3: Summary Readout |
| :---: | :---: | :---: |
| ![Project Charter](agile_docs/confluence_page1_prd.png) | ![Data Dictionary](agile_docs/confluence_page2_dictionary.png) | ![Summary Readout](agile_docs/confluence_page3_readout.png) |

---

## Tools Used and Folder Structure
* **MySQL:** Funnel counts, step-by-step conversion rates, and drop-off calculations using `CASE WHEN` and `LAG()`.
* **Python (`pandas`, `scipy`, `statsmodels`):** Data checks, traffic split verification, two-proportion Z-test, and Welch's t-test.
* **Power BI:** Interactive report with DAX measures, funnel breakdown, device comparison, and daily trends.
* **Jira and Confluence:** Task tracking and documentation.

```text
ecommerce-checkout-funnel-ab-test/
├── agile_docs/                  # Screenshots of Jira board and Confluence pages
├── dashboard/                   # Power BI (.pbix) file and dashboard screenshot
├── data/
│   └── raw/                     # 50,000-row event dataset (checkout_ab_events.csv)
├── notebooks/                   # Jupyter Notebook with Python statistical tests
├── sql/                         # MySQL queries for funnel and drop-off analysis         
└── README.md                    # Project overview and results
```

---

## Key Findings
* **Traffic Split Check:** Users were split evenly (48.18% Control, 51.82% Treatment, Chi-Square *p* > 0.05), confirming there were no issues with how users were assigned to each group.
* **Checkout Conversion Rate:** Increased from **58.86%** in Control to **67.89%** in Treatment. This is an absolute gain of **9.03 percentage points**, or a **15.34% relative improvement** (*p* < 0.0001).
* **Biggest Funnel Drop-Off:** Overall conversion from `Landing Page` (23.44K users) to `Payment Completed` (2.14K users) was **9.1%**. The largest drop-off earlier in the journey happened between `Product View` and `Add to Cart`.
* **Results by Device:** The new checkout performed better across Mobile, Desktop, and Tablet, with Mobile users seeing the biggest improvement.
* **Average Order Value (AOV):** Remained steady at **US$85.83** across both groups (Welch's t-test *p* > 0.05), showing that the new checkout did not reduce how much customers spent per order.

---

## Dashboard Preview
![Executive Dashboard](dashboard/executive_dashboard.png)

---

## Recommendations
1. **Release the New Checkout to All Users:** Roll out the Treatment checkout flow to 100% of Mobile, Desktop, and Tablet traffic to capture the 15.34% lift in completed payments.
2. **Focus Next on Product Pages:** Since the steepest early drop-off happens between viewing a product and adding it to the cart, test clearer pricing, shipping info, or Add-to-Cart button placement next.
3. **Monitor After Launch:** Track refund rates and payment errors for the first week after full release to confirm everything runs smoothly at full traffic.
