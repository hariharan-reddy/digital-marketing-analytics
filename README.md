# 📊 Digital Marketing Performance Analytics

> End-to-end analysis of 1,200 digital marketing records (Jan–Jun 2025): SQL data cleaning, KPI modelling and a 5-page Power BI dashboard, ending in budget recommendations.

![Status](https://img.shields.io/badge/status-completed-brightgreen)
![SQL](https://img.shields.io/badge/SQL-MySQL-blue)
![Power BI](https://img.shields.io/badge/Power_BI-dashboard-yellow)

---

## 🎯 1. Business Problem
Which campaigns, channels and audiences return the most revenue for every rupee of ad spend, and where is budget being wasted?

## 🧭 2. Objectives
- 🧹 Clean and validate the raw campaign data in SQL
- 📐 Build standard KPIs: ROAS, CPA, CPC, CTR, CVR, CAC
- 🔎 Compare performance by campaign, channel, device, region, audience and month
- 💡 Turn findings into budget recommendations

## 📂 3. Dataset
| Item | Detail |
|---|---|
| 📅 Period | 1 Jan 2025 – 30 Jun 2025 |
| 🧾 Records | 1,201 raw → **1,200 clean** |
| 📢 Campaigns | 8 (Email, Google Search, Meta, Display, YouTube, LinkedIn) |
| 📱 Devices | Mobile (738), Desktop (388), Tablet (74) |

## 🛠️ 4. Tools & Skills
| Tool | Used for |
|---|---|
| 🗄️ **MySQL** | Staging table, cleaning, flags, KPI views |
| 📈 **Power BI** | 5-page interactive dashboard with filters |

**Skills shown:** Data cleaning · Data validation · KPI design · SQL aggregation & window functions · Dashboarding · Business storytelling

## 🔄 5. Approach
1. 🧹 **Load:** raw data into `stg_marketing`, all columns as text
2. 🧼 **Clean:** trim blanks, convert dates, cast numbers, flag bad records into `dm_clean`
3. 🧮 **Model:** build `campaign_kpi` and monthly views for the dashboard
4. 📊 **Visualise:** overview, campaign, channel and segment, and trend pages
5. 💡 **Recommend:** actions tied to each finding

## 🧹 6. Data Quality Checks
- ✅ **1,201 rows, 1,200 unique IDs:** one duplicate (`DM0110`) found and removed
- ⚠️ **Invalid date:** `DM0357` has `2025/02/30`, which doesn't exist. It's excluded from trend charts but kept in totals
- 🕳️ **Missing values:** 1 blank each in Region, Audience, Clicks and Spend, flagged in `dm_clean`
- 🔢 **Logic checks:** conversions ≤ leads, new customers ≤ conversions, clicks ≤ impressions. All passed

## 🔍 7. Key Findings

### 📈 Overall performance
| 💰 Spend | 💵 Revenue | 📊 ROAS | 🎯 CVR | 🖱️ CTR | 🧾 CPA | 👥 CAC |
|---|---|---|---|---|---|---|
| ₹3.61M | ₹29.7M | **8.24x** | 5.70% | 2.98% | ₹429.79 | ₹600.92 |

### 🏆 Best performers
- 💌 **Email_Nurture** delivers the highest ROAS (89.10x), but on only about ₹47.8K spend. Verify before scaling.
- 🔎 **Google_Search_Brand** earns the most revenue (₹12.55 Cr-scale, 42.2% of total revenue) at 18.12x ROAS.
- 📡 **Search** is the best channel by volume at 10.38x ROAS.
- 🗓️ **February (9.71x)** and **May (9.44x)** were the strongest months.
- 📱 **Tablet (9.87x)**, **North region (9.17x)** and **Lookalike audiences (9.00x)** lead their groups.

### ⚠️ Problems found
- 🔗 **LinkedIn_LeadGen** holds the largest share of spend (28.1%) but returns only 2.06x ROAS, with the highest CPA at ₹1,480.
- 🚫 **Meta_Prospecting** spent ₹81,954 across 55 records with zero conversions.
- 🎬 **YouTube_Awareness** converts poorly: CVR 0.90%, ROAS 2.85x.
- 📉 **April** was the weakest month: ROAS 6.51x, lowest CTR (2.76%) and CVR (4.87%).
- 👀 **New Visitors** take the largest audience spend (₹1.48M) but have one of the lowest ROAS (7.74x).

## 💡 8. Recommendations
- ➡️ **Shift budget** from LinkedIn_LeadGen and Meta_Prospecting toward Google_Search_Brand and Meta_Retargeting
- 📧 **Scale Email_Nurture gradually**, and check that its ROAS holds as spend rises
- 🎬 **Judge YouTube on awareness, not sales**, and improve its landing page
- 🔬 **Review April**: check ads, landing pages and offers before repeating the same plan
- 👥 **Test more Lookalike audiences** and give extra weight to the North region

> ℹ️ These findings show associations, not proven causes.

## 🖼️ 9. Dashboard Preview
| Page | Preview |
|---|---|
| 1️⃣ Insights & Recommendations | ![Insights](screenshots/01_insights.png) |
| 2️⃣ Overview | ![Overview](screenshots/02_overview.png) |
| 3️⃣ Campaign Performance | ![Campaign](screenshots/03_campaign.png) |
| 4️⃣ Channel & Segment | ![Channel](screenshots/04_channel_segment.png) |
| 5️⃣ Trends | ![Trends](screenshots/05_trends.png) |

## 📁 10. Repository Structure
digital-marketing-analytics/
├── 🧾 sql/ # Staging, cleaning, KPI and analysis scripts
├── 🗃️ data/ # Raw dataset
├── 📊 powerbi/ # .pbix dashboard file
├── 🖼️ screenshots/ # Dashboard pages
└── 🎞️ presentation/ # Stakeholder slides


## ▶️ 11. How to View
1. 📊 Open `powerbi/` in Power BI Desktop
2. 🧾 Run `sql/` in order: staging → cleaning → KPIs
3. 🖼️ Browse `screenshots/` for a quick look

## 👤 12. Author
**Hariharan Reddy R**
💼 Business Analyst · 📍 Chennai, India
🐙 [GitHub](https://github.com/hariharan-reddy) · 🔗 [LinkedIn](linkedin.com/in/hariharan-reddy-r)
