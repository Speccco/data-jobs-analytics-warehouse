# 🏗️ Data Warehouse & Mart Build: Production ETL Pipeline

An end-to-end data engineering pipeline that transforms raw CSV files from Google Cloud Storage into a normalized star schema data warehouse, then builds analytical data marts.
![Data Pipeline Architecture](D:\SQL_Data_Engineering\Project\Images\Project2_Data_Pipeline.png)

---

## 🧾 Executive Summary (For Hiring Managers)

- ✅ Built a complete ETL pipeline from raw CSVs to star schema warehouse to analytical marts
- ✅ Designed a star schema with fact tables, dimensions, and bridge tables for many-to-many relationships
- ✅ Implemented ETL processes with idempotent operations and data quality checks
- ✅ Created specialized data marts (flat, skills, priority) with additive measures and incremental update patterns

---

## 🧩 Problem & Context

Raw job posting data arrives as flat CSV files in Google Cloud Storage—not structured for analytical queries. Analysts need to answer:

- Which skills are most in-demand over time?
- What are hiring trends by company and location?
- How do salary patterns vary by role and skill?

### Challenge

Data teams need a single source of truth system (data warehouse) and specialized data marts to:

- Reduce query complexity
- Improve performance
- Enable consistent analytics across the organization

### Solution

An end-to-end ETL pipeline that:

- Extracts CSVs from cloud storage
- Normalizes data into a star schema warehouse
- Builds optimized analytical data marts

---

## 🧰 Tech Stack

- 🐤 **Database:** DuckDB (OLAP database with GCS integration via httpfs)
- 🧮 **Language:** SQL (DDL + DML transformations)
- 📊 **Data Model:** Star schema (fact + dimension + bridge tables)
- 🛠️ **Development:** VS Code + DuckDB CLI
- 🔧 **Automation:** Master SQL pipeline script
- 📦 **Version Control:** Git/GitHub
- ☁️ **Storage:** Google Cloud Storage

---

## 📂 Repository Structure

```
2_WH_Mart_Build/
├── 01_create_tables_dw.sql        # Star schema DDL
├── 02_load_schema_dw.sql          # GCS data extraction & loading
├── 03_create_flat_mart.sql        # Denormalized flat mart
├── 04_create_skills_mart.sql      # Skills demand mart
├── 05_create_priority_mart.sql    # Priority roles mart
├── 06_update_priority_mart.sql    # Incremental updates (MERGE)
├── build_dw_marts.sql             # Master orchestration script
└── README.md
```

---

## 🏗️ Pipeline Architecture

The pipeline transforms job posting CSVs from Google Cloud Storage into a normalized star schema data warehouse, then builds specialized analytical data marts.

---

## 🧾 Data Warehouse

![Data Warehouse](D:\SQL_Data_Engineering\Project\Images\Data_Warehouse.png)

### Schema Design

- `job_postings_fact` (fact table)
- `company_dim`
- `skills_dim`
- `skills_job_dim` (bridge table)

### Purpose

- Single source of truth for analytics
- Star schema optimized for query performance
- Supports many-to-many relationships via bridge tables

### Grain

- One row per job posting in the fact table

---

## 🧱 Flat Mart

![Flat Mart](D:\SQL_Data_Engineering\Project\Images\Flat_Mart.png)

### Purpose

Denormalized table for fast ad-hoc queries

### Grain

One row per job posting with all dimensions joined

---

## 📊 Skills Mart

![Skills Mart](D:\SQL_Data_Engineering\Project\Images\Skills_Mart.png)

### Purpose

Time-series analysis of skill demand

### Grain

`skill_id + month_start_date + job_title_short`

### Key Features

- Fully additive measures (safe aggregation)
- Monthly trend analysis
- Skill demand tracking over time

---

## 🚀 Priority Mart

![Priority Mart](D:\SQL_Data_Engineering\Project\Images\priority_mart.png)

### Purpose

Track priority roles and job snapshots with incremental updates

### Grain

One row per job posting

### Key Features

- Uses `MERGE` for upsert operations
- Supports INSERT + UPDATE in a single statement
- Production-ready incremental pipeline pattern

### SQL Files

- `05_create_priority_mart.sql` – Initial build
- `06_update_priority_mart.sql` – Incremental MERGE updates

---

## 💻 Data Engineering Skills Demonstrated

### ETL Pipeline Development

- **Extract:** CSV loading from GCS via DuckDB httpfs
- **Transform:** Data cleaning, casting, DATE_TRUNC, CASE logic
- **Load:** Idempotent DROP + CREATE table patterns
- **Incremental Updates:** MERGE-based upserts
- **Orchestration:** Master pipeline SQL script

---

### Dimensional Modeling

- Star schema design (fact + dimension separation)
- Bridge tables for many-to-many relationships
- Proper grain definition for each mart
- Additive metrics (counts/sums) for safe aggregation
- Surrogate key patterns (where applicable)

---

### SQL Techniques

- DDL: CREATE / DROP TABLE
- DML: INSERT INTO ... SELECT
- MERGE: Upsert logic (INSERT + UPDATE + DELETE patterns)
- CTEs: Complex transformations
- DATE_TRUNC for time-based modeling
- CASE WHEN for boolean flag normalization
- STRING_AGG and data cleaning functions

---

### Data Quality & Production Practices

- Idempotent pipeline design (safe reruns)
- Data validation at each stage
- Strong type enforcement (VARCHAR, BOOLEAN, TIMESTAMP)
- Logical schema separation
- Structured execution via master script
