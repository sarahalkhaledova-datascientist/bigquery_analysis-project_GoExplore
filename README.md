# GoExplore Analytics — From Spreadsheet to Smart Dashboard

## Overview
GoExplore is a sporting goods company operating across 21 countries with 562 retailers and over €1.3B in total revenue. Following the unexpected departure of the company's only data scientist, this project was built from scratch to deliver a full analytics infrastructure — starting from a single raw spreadsheet and ending with an interactive, multi-page dashboard connected to BigQuery.

---

## Business Goals
The project was driven by two key stakeholder requests:

**1. Market Expansion**
The European Division head plans to enter 4 new markets — Czech Republic, Norway, Poland, and Portugal — within 3 years. The goal was to estimate expected market sizes by benchmarking against existing markets using population and GDP comparisons.

**2. Retailer & Product Performance**
The head of Retailer Connections wanted to understand whether specialty stores (Golf Shops, Eyewear Stores) perform differently from general stores (Outdoors Shops, Sports Stores), using metrics like Average Order Value, Revenue per Store, and Orders per Store.

---

## Dataset
The raw data consisted of 4 interrelated tables:

| Table | Key Columns |
|-------|------------|
| **Products** | Product number, Line, Type, Brand, Color, Unit Cost, Unit Price |
| **Sales** | Retailer code, Product number, Order method, Date, Quantity, Unit Price, Unit Sale Price |
| **Order Methods** | Order method code, Order method type |
| **Retailers** | Retailer code, Name, Type, Country |

---

## Feature Engineering
New columns were created to enrich the raw data:

**Products Table**
- `Profit Margin %` = (Unit Price - Unit Cost) / Unit Price × 100
- `Markup %` = (Unit Price - Unit Cost) / Unit Cost × 100
- `Price Category` = Budget / Mid-Range / Premium based on Unit Price

**Sales Table**
- `Revenue` = Quantity × Unit Sale Price
- `Discount %` = (Unit Price - Unit Sale Price) / Unit Price × 100
- `Month`, `Year`, `Year-Month` for time-based analysis
- `Avg Order Value` = Unit Sale Price / Quantity

---

## Dashboard Pages
The final dashboard was built in Google Looker Studio connected to BigQuery and covers 4 pages:

**1. Market Expansion**
- Revenue by Country
- Revenue per Retailer by Country
- Countries Performance Breakdown (Retailer Count, Total Revenue, Revenue Share %, Units per Retailer)

**2. Product & Store**
- Revenue per Store by Store Category (General vs Specialty)
- Revenue per Store by Retailer Type
- Top Product Types by Revenue and Quantity

**3. Business Performance Over Time**
- Total Revenue over Time (2015–2018)
- Quantity over Time
- Growth Rate by Month
- Revenue over Time by Country

**4. Product Analysis**
- Top 5 Products by Revenue
- Top Product Types by Revenue
- Key KPIs: Total Revenue, AVG Product Price, Total Orders, Total Units Sold

---

## Key Findings

### 📍 Market Expansion
- The US leads with €197M revenue across 104 retailers
- European markets like Germany (€105M) and France (€53M) show strong performance and serve as benchmarks for new market estimations
- Revenue per Retailer varies significantly — Korea averages 126.7K units per retailer vs US at 33.1K

### 🏪 Retailer & Product Performance
- **Golf Shops** generate the highest revenue per store at €1.94M — nearly 3x that of Sports Stores (€695K)
- **Specialty stores** (36.2%) outperform General stores (63.8%) on a per-store basis
- **Eyewear** is the top product type by revenue at €205M, driven by high volume (4.5M units)
- **Woods and Irons** lead in revenue per unit sold

### 📈 Business Growth
- Consistent revenue growth from 2015 to 2018
- 2017 shows higher revenue despite lower sales volume — indicating a shift toward higher-priced products
- Overall Avg. Growth Rate: 107.35%

---

## Tools Used
- **Google Sheets** — Data exploration, feature engineering, Pivot Tables
- **BigQuery (SQL)** — Data warehousing and analytical queries
- **Google Looker Studio** — Interactive dashboard and data visualization

---

## KPIs Tracked
| KPI | Value |
|-----|-------|
| Total Revenue | €1.3B |
| Total Orders | 149,257 |
| Total Units Sold | 19.8M |
| Number of Retailers | 562 |
| Inactive Retailers | 273 |
| Avg Order Value | €2.6M |
| Avg Product Price | €100.04 |
| Avg Growth % | 107.35% |

--- 

## 🔗 Live Dashboard
[View Dashboard on Looker Studio]([https://your-looker-studio-link-here](https://datastudio.google.com/reporting/8cad7480-5da6-4236-8434-3ea1149075e8/page/tEnnC))
