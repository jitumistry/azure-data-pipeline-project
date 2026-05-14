# Setup Guide — Azure End-to-End Data Engineering Pipeline

This guide walks you through setting up the complete pipeline from scratch.  
Estimated time: **2–3 hours** for first-time setup.

---

## Prerequisites

Before you begin, make sure you have:

- An active **Azure subscription** (free tier works)
- **Azure CLI** installed → [Install guide](https://learn.microsoft.com/en-us/cli/azure/install-azure-cli)
- **Python 3.8+** installed locally
- **Power BI Desktop** installed → [Download](https://powerbi.microsoft.com/desktop)
- **Git** installed locally

---

## Step 1 — Clone the Repository

```bash
git clone https://github.com/jitumistry/azure-data-pipeline-project.git
cd azure-data-pipeline-project
```

---

## Step 2 — Azure Resource Group

All resources in this project live in a single resource group.

1. Go to [portal.azure.com](https://portal.azure.com)
2. Search for **"Resource groups"** → click **"+ Create"**
3. Fill in:
   - **Subscription**: your subscription
   - **Resource group name**: `AW-project`
   - **Region**: `Central India` (or your preferred region)
4. Click **"Review + Create"** → **"Create"**

---

## Step 3 — Azure Data Lake Storage Gen2 (ADLS)

This is the central storage for all pipeline data.

### 3.1 Create the Storage Account

1. Search for **"Storage accounts"** → **"+ Create"**
2. Fill in:
   - **Resource group**: `AW-project`
   - **Storage account name**: `aw-project-storage`
   - **Region**: `Central India`
   - **Performance**: Standard
   - **Redundancy**: LRS (Locally Redundant)
3. Go to the **"Advanced"** tab → enable **"Hierarchical namespace"** ✅  
   *(This is what makes it ADLS Gen2)*
4. Click **"Review + Create"** → **"Create"**

### 3.2 Create Containers (Zones)

1. Open the storage account → left menu → **"Containers"**
2. Create two containers:

| Container name | Access level |
|---|---|
| `bronze` | Private |
| `silver` | Private |

---

## Step 4 — Azure Data Factory (ADF)

ADF is the orchestration engine. It pulls 10 dataset files from the GitHub API and lands them in the Bronze zone.

### 4.1 Create ADF Instance

1. Search for **"Data factories"** → **"+ Create"**
2. Fill in:
   - **Resource group**: `AW-project`
   - **Name**: `aw-project-adf-jitu`
   - **Region**: `Central India`
   - **Version**: V2
3. Click **"Review + Create"** → **"Create"**
4. Once deployed, click **"Launch Studio"**

### 4.2 Create Linked Services

You need two linked services: one for the GitHub API source and one for ADLS.

**Linked Service 1 — HTTP (GitHub API source)**

1. In ADF Studio → **Manage** tab → **Linked services** → **"+ New"**
2. Search for **"HTTP"** → select it
3. Fill in:
   - **Name**: `LS_HTTP_GitHub`
   - **Base URL**: `https://raw.githubusercontent.com/<your-repo-path>/`
   - **Authentication type**: Anonymous
4. Click **"Test connection"** → **"Create"**

**Linked Service 2 — ADLS Gen2**

1. **Manage** → **Linked services** → **"+ New"**
2. Search for **"Azure Data Lake Storage Gen2"** → select it
3. Fill in:
   - **Name**: `LS_ADLS_Bronze`
   - **Authentication method**: System Assigned Managed Identity
   - **Storage account**: `aw-project-storage`
4. Click **"Test connection"** → **"Create"**

### 4.3 Create Datasets

**Dataset 1 — Source (HTTP)**

1. **Author** tab → **Datasets** → **"+ New dataset"**
2. Choose **HTTP** → **DelimitedText (CSV)**
3. Name it `DS_Source_HTTP`
4. Linked service: `LS_HTTP_GitHub`
5. Check **"First row as header"**
6. Add a parameter: `fileName` (type: String)
7. Set relative URL to: `@dataset().fileName`

**Dataset 2 — Sink (ADLS Bronze)**

1. **Datasets** → **"+ New dataset"**
2. Choose **Azure Data Lake Storage Gen2** → **DelimitedText**
3. Name it `DS_Sink_Bronze`
4. Linked service: `LS_ADLS_Bronze`
5. File path: `bronze` / `@dataset().fileName`
6. Add a parameter: `fileName` (type: String)

### 4.4 Create the Pipeline

1. **Author** → **Pipelines** → **"+ New pipeline"**
2. Name it: `PL_Ingest_GitHub_To_Bronze`

**Add a parameter to the pipeline:**

1. Click on the pipeline canvas (empty area)
2. Go to **Parameters** tab → **"+ New"**
3. Name: `datasetList`, Type: Array

**Add ForEach Activity:**

1. Drag **"ForEach"** from Activities panel onto the canvas
2. In the **Settings** tab:
   - Items: `@pipeline().parameters.datasetList`
   - Check **"Sequential"** (uncheck for parallel runs)

**Add Copy Activity inside ForEach:**

1. Click the pencil icon on the ForEach to open it
2. Drag **"Copy data"** activity inside
3. **Source tab**:
   - Dataset: `DS_Source_HTTP`
   - fileName parameter: `@item().fileName`
4. **Sink tab**:
   - Dataset: `DS_Sink_Bronze`
   - fileName parameter: `@item().fileName`

### 4.5 Set Default Parameter Values

Click on the pipeline canvas → **Parameters** tab → set the default value for `datasetList`:

```json
[
  { "fileName": "dataset_01.csv" },
  { "fileName": "dataset_02.csv" },
  { "fileName": "dataset_03.csv" },
  { "fileName": "dataset_04.csv" },
  { "fileName": "dataset_05.csv" },
  { "fileName": "dataset_06.csv" },
  { "fileName": "dataset_07.csv" },
  { "fileName": "dataset_08.csv" },
  { "fileName": "dataset_09.csv" },
  { "fileName": "dataset_10.csv" }
]
```

> Replace the file names above with your actual dataset file names from the GitHub API.

### 4.6 Publish and Trigger

1. Click **"Publish All"** at the top to save everything
2. Click **"Add trigger"** → **"Trigger now"** to run manually
3. Go to **Monitor** tab to watch the pipeline run

---

## Step 5 — Access Connector for Azure Databricks

The Access Connector allows Databricks to read/write ADLS Gen2 securely — no storage keys or secrets needed.

### 5.1 Create the Access Connector

1. Search for **"Access Connector for Azure Databricks"** → **"+ Create"**
2. Fill in:
   - **Resource group**: `AW-project`
   - **Name**: `access-connector`
   - **Region**: `Central India`
3. Click **"Review + Create"** → **"Create"**

### 5.2 Assign Storage Role to the Connector

1. Go to your storage account `aw-project-storage`
2. Left menu → **"Access control (IAM)"** → **"+ Add"** → **"Add role assignment"**
3. Role: **Storage Blob Data Contributor**
4. Assign access to: **Managed identity**
5. Select: `access-connector` (under Access Connector for Azure Databricks)
6. Click **"Save"**

---

## Step 6 — Azure Databricks

Databricks reads from Bronze, transforms the data using PySpark, and writes cleaned data to Silver.

### 6.1 Create Databricks Workspace

1. Search for **"Azure Databricks"** → **"+ Create"**
2. Fill in:
   - **Resource group**: `AW-project`
   - **Workspace name**: `adb-aw-project`
   - **Region**: `Central India`
   - **Pricing tier**: Standard (or Trial for free)
3. Click **"Review + Create"** → **"Create"**
4. Once deployed → **"Launch Workspace"**

### 6.2 Create a Cluster

1. In Databricks → left menu → **"Compute"** → **"+ Create compute"**
2. Fill in:
   - **Cluster name**: `aw-cluster`
   - **Single node** (enough for dev/portfolio)
   - **Databricks runtime**: 13.x LTS (includes Apache Spark, Scala)
   - **Node type**: Standard_DS3_v2 (or smallest available)
   - **Terminate after**: 30 minutes of inactivity
3. Click **"Create compute"**

### 6.3 Configure ADLS Access via Access Connector

1. Left menu → **"Settings"** → **"Configuration"** (or open your notebook and run):

```python
# Mount ADLS using the Access Connector (Managed Identity — no keys needed)
configs = {
    "fs.azure.account.auth.type": "CustomAccessToken",
    "fs.azure.account.custom.token.provider.class": spark.conf.get(
        "spark.databricks.passthrough.adls.gen2.tokenProviderClassName"
    )
}

# Alternative: use OAuth with Access Connector
spark.conf.set(
    "fs.azure.account.auth.type.aw-project-storage.dfs.core.windows.net",
    "ManagedIdentity"
)
```

Or use **Unity Catalog** external location (recommended for newer workspaces):

1. Go to **Data** → **"+ Add"** → **"Add an external location"**
2. Enter your ADLS Gen2 URL: `abfss://bronze@aw-project-storage.dfs.core.windows.net/`
3. Select the Access Connector you created in Step 5

### 6.4 Upload and Run the Transformation Notebook

1. Left menu → **"Workspace"** → **"Import"**
2. Upload `databricks/notebooks/silver_layer.ipynb` from this repo
3. Attach the notebook to `aw-cluster`
4. Run all cells

The notebook:
- Reads all 10 datasets from the Bronze zone
- Performs schema validation, null handling, type casting, joins
- Writes output to the Silver zone in Delta format

**Key paths used in the notebook:**

```python
bronze_path = "abfss://bronze@aw-project-storage.dfs.core.windows.net/"
silver_path = "abfss://silver@aw-project-storage.dfs.core.windows.net/"
```

---

## Step 7 — Azure Synapse Analytics

Synapse creates the serving layer on top of the Silver zone data.

### 7.1 Create Synapse Workspace

1. Search for **"Azure Synapse Analytics"** → **"+ Create"**
2. Fill in:
   - **Resource group**: `AW-project`
   - **Workspace name**: `aw-project-synapse`
   - **Region**: `Central India`
   - **Data Lake Storage Gen2**: select `aw-project-storage`
   - **File system name**: `silver`
3. Set an **SQL administrator** username and password (save these!)
4. Click **"Review + Create"** → **"Create"**
5. Once deployed → **"Open Synapse Studio"**

### 7.2 Run SQL Scripts in Order

Open Synapse Studio → left menu → **"Develop"** → **"+ SQL script"**

**Script 1 — Create Schema** (`synapse/create_schema.sql`)

```sql
-- Run this first
CREATE DATABASE aw_project_db;

USE aw_project_db;

CREATE SCHEMA reporting;
```

**Script 2 — Create External Tables** (`synapse/create_external_tables.sql`)

```sql
-- Create a data source pointing to Silver zone
CREATE EXTERNAL DATA SOURCE silver_zone
WITH (
    LOCATION = 'abfss://silver@aw-project-storage.dfs.core.windows.net/'
);

-- Create file format for Delta/Parquet
CREATE EXTERNAL FILE FORMAT parquet_format
WITH (FORMAT_TYPE = PARQUET);

-- Example: create one external table per dataset
CREATE EXTERNAL TABLE reporting.dataset_01
WITH (
    LOCATION = 'dataset_01/',
    DATA_SOURCE = silver_zone,
    FILE_FORMAT = parquet_format
)
AS SELECT * FROM OPENROWSET(
    BULK 'dataset_01/',
    DATA_SOURCE = 'silver_zone',
    FORMAT = 'PARQUET'
) AS r;
```

> Repeat the external table creation for all 10 datasets.

**Script 3 — Create Views** (`synapse/create_views.sql`)

```sql
-- Example reporting view
CREATE VIEW reporting.v_summary
AS
SELECT
    d1.id,
    d1.name,
    d2.value,
    d2.category,
    GETDATE() AS loaded_at
FROM reporting.dataset_01 d1
JOIN reporting.dataset_02 d2
    ON d1.id = d2.id;
```

> Adapt the view logic to match your actual dataset columns and business metrics.

### 7.3 Get the Serverless SQL Endpoint

1. In Synapse Studio → left menu → **"Manage"** → **"SQL pools"**
2. Note down the **Serverless SQL endpoint** — looks like:  
   `aw-synapse-project.sql.azuresynapse.net`  
3. You will use this to connect Power BI in the next step.

---

## Step 8 — Power BI

Power BI connects to Synapse and builds the final dashboard.

### 8.1 Connect Power BI to Synapse

1. Open **Power BI Desktop**
2. Click **"Get data"** → search for **"Azure Synapse Analytics (SQL DW)"**
3. Fill in:
   - **Server**: `aw-synapse-project.sql.azuresynapse.net`
   - **Database**: `aw_project_db`
   - **Data connectivity mode**: DirectQuery *(keeps data fresh)*
4. Click **OK** → sign in with your Azure account
5. In the Navigator, select your views under `reporting` schema → click **"Load"**

### 8.2 Build Your Dashboard

Suggested visuals to add:

| Visual type | What to show |
|---|---|
| Card | Total record count |
| Bar chart | Top 10 by category |
| Line chart | Trend over time |
| Table | Detailed breakdown |
| Slicer | Filter by region or date |

### 8.3 Publish to Power BI Service (optional)

1. Click **"Publish"** in Power BI Desktop
2. Sign in to your Power BI account
3. Choose your workspace → publish
4. Share the dashboard link in your README and CV

---

## Step 9 — Add a Schedule Trigger in ADF (optional but recommended)

1. Go back to ADF Studio → **Author** → open `PL_Ingest_GitHub_To_Bronze`
2. Click **"Add trigger"** → **"New/Edit"**
3. Create a new trigger:
   - **Type**: Schedule
   - **Recurrence**: Daily at 6:00 AM
4. Click **"OK"** → **"Publish All"**

This makes your pipeline production-like — data refreshes automatically every day.

---

## Verification Checklist

After completing all steps, verify the following:

- [ ] ADF pipeline ran successfully (Monitor tab shows green)
- [ ] Bronze container has 10 files in ADLS
- [ ] Databricks notebook ran without errors
- [ ] Silver container has transformed Delta files
- [ ] Synapse external tables return data when queried
- [ ] Power BI dashboard loads data from Synapse views
- [ ] ADF schedule trigger is active

---

## Common Issues & Fixes

| Issue | Cause | Fix |
|---|---|---|
| ADF Copy Activity fails | ADLS linked service auth error | Re-check the Managed Identity role assignment in Step 5.2 |
| Databricks can't read Bronze | Access Connector not configured | Run the `spark.conf.set` block in the notebook first |
| Synapse external table returns empty | Wrong Silver path | Verify the `LOCATION` in the external table matches your actual folder name |
| Power BI can't connect to Synapse | Wrong endpoint | Use the **serverless** endpoint, not the dedicated SQL pool endpoint |
| ADF ForEach fails on one file | File not found in API | Check the file names in the `datasetList` parameter match the GitHub API response |

---

## Resources

- [Azure Data Factory docs](https://learn.microsoft.com/en-us/azure/data-factory/)
- [Azure Databricks docs](https://learn.microsoft.com/en-us/azure/databricks/)
- [Azure Synapse Analytics docs](https://learn.microsoft.com/en-us/azure/synapse-analytics/)
- [ADLS Gen2 docs](https://learn.microsoft.com/en-us/azure/storage/blobs/data-lake-storage-introduction)
- [Power BI + Synapse](https://learn.microsoft.com/en-us/azure/synapse-analytics/quickstart-power-bi)
