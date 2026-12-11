# Logistics Cost Optimization & OTIF Performance Analytics

## Project Overview

This project analyses logistics expenditure, transportation performance and delivery reliability to identify potential cost optimization opportunities while maintaining customer service levels.

The primary business objective is to evaluate opportunities for a **12% reduction in total logistics costs while maintaining On-Time In-Full (OTIF) performance at or above 95%.**

The analysis covers shipment costs, transportation modes, routes, freight forwarders, delivery performance, expedite charges and monthly expenditure trends.

**Tools:** Microsoft Excel | SQL | Python | Power BI

## Business Objectives

- Analyse overall logistics expenditure and identify major cost contributors.
- Compare Air and Sea transportation costs and service performance.
- Evaluate route-level and freight-forwarder performance.
- Assess OTIF, on-time delivery, in-full delivery and lead time.
- Identify opportunities to control expedited shipment costs.
- Examine historical cost trends and develop forecasting models.
- Estimate potential savings scenarios against a 12% cost reduction target.
- Develop an interactive dashboard for management reporting.

## Dataset Overview

The analysis uses five interconnected datasets:

| Dataset | Description |
|---|---|
| Shipments | Shipment details, transportation costs, weight and delivery information |
| Orders | Order quantities, order values and promised delivery dates |
| Customers | Customer and destination information |
| Routes | Route-level transportation information |
| Forwarders | Freight-forwarder information |

The consolidated analytical dataset contains **3,000 shipment records** and 43 columns after joining the five datasets.

*Note: This repository presents an analytical case study using the project dataset. Findings should be interpreted in the context of that dataset, not as verified results from an actual employer's operations.*

## Technology Stack & Methodology

### 1. Microsoft Excel

- Imported and consolidated five datasets using Power Query.
- Used Left Outer Joins to combine shipment, order, customer, route and forwarder information.
- Created calculated fields for total logistics cost, lead time, on-time delivery, in-full delivery, OTIF and cost per kg.
- Developed Pivot Table analyses covering transportation modes, countries, routes, forwarders, delays and exceptions.
- Examined cost distribution and delivery performance.

### 2. SQL – MySQL

- Created and worked with five relational tables.
- Performed data quality checks for missing values, duplicate records and referential integrity.
- Used multi-table joins to consolidate shipment and business information.
- Created a reusable analytical view: `vw_logistics_master`.
- Analysed logistics expenditure by transportation mode, route and freight forwarder.
- Evaluated expedite costs, shipment exceptions and delivery performance.
- Developed route and forwarder cost optimization scenarios.

### 3. Python – Data Analysis & Predictive Modelling

Libraries used:

- Pandas
- NumPy
- Matplotlib
- Seaborn
- SciPy
- Scikit-learn

Analytical activities:

- Data cleaning, merging and validation.
- Exploratory Data Analysis (EDA).
- Cost component and transportation mode analysis.
- Route and freight-forwarder performance analysis.
- Statistical testing of expedite costs and OTIF relationships.
- Outlier detection using the Interquartile Range (IQR) method.
- Monthly logistics cost forecasting.
- Shipment-level cost-driver regression.
- Evaluation of potential cost optimization scenarios.

**Forecasting:** Linear regression achieved a MAPE of 8.33%, compared with 9.01% for a three-month moving average, using a six-month walk-forward validation period.

**Cost prediction:** A pre-shipment operational regression model achieved an R² of 91.37% on the test set. This is an exploratory model result and is not evidence of external production performance.

### 4. Power BI – Interactive Dashboard

Developed a five-page interactive report:

1. **Executive Overview** – Logistics expenditure, shipment volume, cost per shipment, OTIF, lead time and expedite costs.
2. **Transport Mode Analysis** – Air versus Sea cost, shipment volume, cost per kg, lead time and OTIF.
3. **Route & Forwarder Performance** – Route-level expenditure and forwarder cost and delivery performance.
4. **OTIF & Delivery Performance** – On-time delivery, in-full delivery, OTIF and lead time.
5. **Cost Optimization Opportunities** – Savings scenarios, cost component contribution and reduction targets.

Additional Power BI features:
- DAX measures for business KPIs.
- Calendar table for time-based analysis.
- Interactive date, transportation mode and cost component slicers.
- Page navigation and reset filters.
- Visual tooltips and target reference lines.

## Key Business Findings

### 1. Logistics Cost Baseline

| KPI | Result |
|---|---:|
| Total Logistics Cost | $1,986,316.34 |
| Total Shipments | 3,000 |
| Average Logistics Cost per Shipment | $662.11 |
| Average Lead Time | 16.07 days |
| On-Time Delivery | 96.50% |
| In-Full Delivery | 98.80% |
| OTIF | 95.43% |
| Total Expedite Cost | $100,964.20 |
| Weighted Freight Cost / Revenue | 7.98% |

### 2. Cost Component Analysis

| Cost Component | Share of Total Logistics Cost |
|---|---:|
| Freight | 51.59% |
| Handling & Last Mile | 18.02% |
| Customs Clearance | 15.34% |
| Fuel Surcharge | 8.16% |
| Expedite Fees | 5.08% |
| Insurance | 1.81% |

Freight, handling and customs clearance together account for approximately **84.95% of total logistics expenditure**, making them the primary areas for further cost optimization.

### 3. Air vs Sea Transportation

| KPI | Air | Sea |
|---|---:|---:|
| Shipments | 2,033 | 967 |
| Total Logistics Cost | $1,528,386.47 | $457,929.87 |
| Average Cost per Shipment | $751.79 | $473.56 |
| Cost per KG | $9.11 | $5.69 |
| Average Lead Time | 6.79 days | 35.57 days |
| OTIF | 95.47% | 95.35% |

Air transportation provides faster delivery but has a higher cost per kg. Sea transportation is more economical per kg but has significantly longer lead times.

This highlights the importance of balancing transportation costs against customer delivery commitments rather than recommending a blanket shift from Air to Sea.

### 4. Delivery Performance

Overall OTIF was 95.43%, marginally above the 95% target.

The analysis examined route-level, forwarder-level and transportation-mode delivery performance to identify areas requiring operational attention.

### 5. Cost Optimization Scenarios

The project evaluated the following illustrative savings scenarios:

| Scenario | Estimated Savings |
|---|---:|
| 5% Cost Reduction | $99,315.82 |
| 10% Cost Reduction | $198,631.63 |
| 15% Cost Reduction | $297,947.45 |

The 12% reduction objective translates into approximately **$238,357.96 in required savings**.

A reduction of approximately 14.13% across the three largest cost components would be required to meet this objective if savings were sourced entirely from freight, handling and customs clearance.

These figures represent scenario calculations and proposed opportunities, not realized or validated savings.

## Project Deliverables

- Excel-based data preparation and Pivot Table analysis.
- SQL database analysis and reusable master view.
- Python Jupyter Notebook covering EDA, forecasting and regression.
- Power BI report with five interactive pages.
- Business findings and cost optimization recommendations.

## Repository Structure

```text
logistics-cost-optimization-analytics/
│
├── excel-analysis/
│   └── logistics_analysis.xlsx
│
├── sql-analysis/
│   ├── table_creation.sql
│   ├── data_validation.sql
│   └── logistics_analysis.sql
│
├── python-analysis/
│   └── logistics_cost_analysis.ipynb
│
├── powerbi-dashboard/
│   └── logistics_dashboard.pbix
│
├── screenshots/
│   ├── executive_overview.png
│   ├── transport_mode_analysis.png
│   ├── route_forwarder_performance.png
│   ├── otif_delivery_performance.png
│   └── cost_optimization.png
│
└── README.md
```

*The filenames above are suggested. Update the structure to match the files actually uploaded.*

## Conclusion

This case study demonstrates an end-to-end analytical workflow combining data preparation, relational database querying, exploratory analysis, statistical methods, forecasting, regression and interactive business intelligence reporting.

The findings provide a structured basis for evaluating logistics cost drivers, monitoring delivery performance and prioritizing potential cost optimization initiatives.

**Core Skills Demonstrated:** Data Cleaning | Power Query | Excel | MySQL | SQL Joins | Python | Pandas | Exploratory Data Analysis | Statistical Analysis | Forecasting | Regression | DAX | Power BI | Business Analytics
