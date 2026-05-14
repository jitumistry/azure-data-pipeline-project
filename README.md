# 🚀 Azure End-to-End Data Engineering Pipeline

![Azure](https://img.shields.io/badge/Azure-Data%20Factory-0078D4?style=flat&logo=microsoftazure)
![Databricks](https://img.shields.io/badge/Azure-Databricks-FF3621?style=flat&logo=databricks)
![Synapse](https://img.shields.io/badge/Azure-Synapse%20Analytics-0078D4?style=flat&logo=microsoftazure)
![Power BI](https://img.shields.io/badge/Power%20BI-Dashboard-F2C811?style=flat&logo=powerbi)
![Status](https://img.shields.io/badge/Status-Active-brightgreen)

An end-to-end cloud data pipeline built on Microsoft Azure that ingests **10 datasets** from a public API, transforms raw data using PySpark on Azure Databricks, models it in Synapse Analytics, and visualises insights in Power BI — following the **Medallion Architecture (Bronze → Silver → Gold)**.

---

## 📐 Architecture

![Architecture Diagram](https://raw.githubusercontent.com/jitumistry/azure-data-pipeline-project/refs/heads/main/Pipeline%20Architecture/azure_pipeline_architecture_real.svg?token=GHSAT0AAAAAAD366WGTQGUO5DUHLR526V6Y2QFRUQA)

---

## 🛠️ Tech Stack

| Layer | Tool | Purpose |
|---|---|---|
| Ingestion | Azure Data Factory | Dynamic pipeline with ForEach loop + Copy Activity |
| Storage | Azure Data Lake Storage Gen2 | Bronze / Silver / Gold zone storage |
| Compute | Azure Databricks (PySpark) | Data cleaning & transformation |
| Auth | Access Connector for Azure Databricks | Secure ADLS ↔ Databricks access |
| Serving | Azure Synapse Analytics | SQL DB, schemas, views, external tables |
| Reporting | Power BI | Interactive business dashboards |

---

## 📁 Project Structure

```
azure-data-pipeline-project/
│
├── README.md
├── architecture/
│   └── architecture-diagram.png
│
├── adf-pipelines/
│   └── pipeline_definition.json        ← ADF ForEach + Copy Activity config
│
├── databricks/
│   └── notebooks/
│       └── transformation.py           ← PySpark transformation logic
│
├── synapse/
│   ├── create_schema.sql               ← Schema setup
│   ├── create_external_tables.sql      ← External table definitions
│   └── create_views.sql                ← Reporting views
│
├── data/
│   └── sample_data.csv                 ← Small sample for reference
│
└── docs/
    └── setup-guide.md                  ← Step-by-step setup instructions
```

---

## 🔄 Pipeline Flow

```
GitHub API (10 dataset files)
        │
        ▼
[ADF] ForEach Loop with Dynamic Parameters
        │  Copy Activity per dataset
        ▼
ADLS Gen2 — Bronze Zone (raw CSV/JSON files)
        │
        ▼
[Databricks] PySpark Transformation Notebook
  - Schema validation & null handling
  - Data type casting
  - Joins & enrichment
  - Deduplication
        │
        ▼
ADLS Gen2 — Silver Zone (cleaned Delta tables)
        │
        ▼
[Synapse Analytics]
  - SQL Database
  - Custom Schema
  - External Tables (pointing to Silver zone)
  - Views for reporting
        │
        ▼
[Power BI] — Interactive Dashboard
```

---

## ⚙️ Key Implementation Details

### 1. ADF — Dynamic ForEach Pipeline
- Used a **JSON parameter file** containing all 10 dataset URLs from the GitHub API
- A **ForEach activity** iterates over the list dynamically — no hardcoded dataset names
- Inside each loop: a **Copy Activity** pulls each file and lands it in `/bronze/<dataset_name>/`
- This design makes adding new datasets a config change, not a code change

### 2. Databricks — PySpark Transformation
- Connected to ADLS Gen2 using **Access Connector for Azure Databricks** (no keys/secrets exposed)
- Reads raw files from the Bronze zone
- Applies transformations: null handling, type casting, joins across datasets
- Writes cleaned data to the Silver zone in **Delta format** for reliability

### 3. Synapse Analytics — Serving Layer
- Created a dedicated **SQL Database** inside Synapse workspace
- Defined a **custom schema** to namespace reporting objects
- Created **External Tables** pointing directly to Silver zone Delta files
- Created **Views** on top of external tables for Power BI consumption

### 4. Power BI — Reporting
- Connected Power BI to Synapse using the **Synapse serverless SQL endpoint**
- Loaded views directly into Power BI data model
- Built dashboards showing key business metrics

---

## 📊 Dataset

- **Source**: Public GitHub API (10 CSV/JSON files)
- **Size**: ~1.5 GB raw data
- **Records**: ~3 million rows across all datasets
- **Location**: `Central India` region on Azure

---

## 🚀 How to Run

### Prerequisites
- Azure subscription with resource group created
- Azure Data Factory, Databricks, Synapse, ADLS Gen2 provisioned
- Power BI Desktop installed

### Steps

1. **Clone this repo**
   ```bash
   git clone https://github.com/jitumistry/azure-data-pipeline-project.git
   ```

2. **Set up ADLS Gen2 containers**
   - Create containers: `bronze`, `silver` in your storage account

3. **Import ADF Pipeline**
   - In ADF Studio → Author → Import from `adf-pipelines/pipeline_definition.json`

4. **Configure Databricks**
   - Upload `databricks/notebooks/transformation.py` to your Databricks workspace
   - Configure the Access Connector under Databricks → Settings → Storage

5. **Run Synapse SQL scripts**
   ```sql
   -- Run in order:
   -- 1. synapse/create_schema.sql
   -- 2. synapse/create_external_tables.sql
   -- 3. synapse/create_views.sql
   ```

6. **Trigger ADF Pipeline**
   - In ADF Studio → Trigger Now (or set a schedule trigger)

7. **Connect Power BI**
   - Open Power BI Desktop → Get Data → Azure Synapse Analytics
   - Use your Synapse serverless SQL endpoint
   - Load the views and build your dashboard

---

## 💡 What I Learned

- Designing **dynamic, reusable ADF pipelines** using ForEach loops and parameterisation
- Implementing **Medallion Architecture** (Bronze/Silver/Gold) on Azure Data Lake
- Securing cloud resource access using **Access Connector** (no hardcoded credentials)
- Writing **PySpark transformation logic** for real-world messy datasets
- Creating **external tables and views** in Synapse Analytics for efficient serving
- End-to-end **Power BI integration** with a cloud data warehouse

---

## 📬 Contact

**Jitu Mistry**
- GitHub: [@jitumistry](https://github.com/jitumistry)
- LinkedIn: [linkedin.com/in/jitumistry](https://linkedin.com/in/jitumistry)
