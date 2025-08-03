# Savannah Informatics Healthcare Data Analysis Project

## Project Overview

This project was undertaken as part of a data analyst technical assessment by **Savannah Informatics**, a health-tech company based in Nairobi, Kenya. The objective was to clean, integrate, analyze, and visualize hospital-related financial data (both outpatient and inpatient charges) in order to derive meaningful insights across providers, locations, and diagnosis codes.

---

## Data Sources and Format

The following datasets were provided:

- `outpatient_charges.db` – SQLite database with outpatient data for **2011 to 2013**, each year stored as a separate table.
- `inpatient_2011.csv`, `inpatient_2012.csv`, `inpatient_2013.csv` – Annual inpatient records.
- `general_info.csv` – Hospital general information including mortality measures.
- `ICD10 Ranges.csv` – Created manually from ICD API and external references, mapping codes to ICD-10 Chapters and Blocks.

All data formats were harmonized and integrated into a SQL Server database using **SSMS**, and later visualized through **Power BI**, after pre-processing in **Jupyter Notebook**.

---

## Data Modeling

The cleaned and enriched data was organized into the following tables:

1. **Hospitals** – Hospital metadata and mortality scores  
2. **Outpatient_Charges** – Aggregated outpatient charges (2011–2013) with provider and APC info  
3. **Inpatient_Charges** – Aggregated inpatient records (2011–2013) with ICD categories  
4. **ICD10_Categories** – Mapping ICD codes to Chapters and Blocks

Each table includes a `year` column for time-series analysis.

---

## Analytical Objectives

The following key analyses were performed:

### 1. **Payment Ranking by Provider**
- **Objective**: Rank average Medicare payments for both outpatient and inpatient services, **per year**.
- **Tool**: SQL + Power BI

### 2. **Time Series APC Trend Analysis**
- **Objective**: Track changes in average outpatient charges **by APC code** and **by provider** over 2011–2013.
- **Tool**: Power BI (Line and Area Charts)

### 3. **Geospatial Analysis of Emergency Services**
- **Objective**: Identify affordable providers **by state** offering emergency-related APCs.
- **Tool**: Power BI (Choropleth maps, slicers)

### 4. **Top 10 ICD10 Diagnoses by State**
- **Objective**: Analyze **inpatient discharges** by ICD10 category and state to determine top diagnoses.
- **Tool**: SQL + ICD block matching + Power BI

---

## Tools and Technologies Used

| Tool            | Purpose                                   |
|-----------------|-------------------------------------------|
| **SQL Server**  | Database design, transformation, queries  |
| **Jupyter Notebook** | Data pre-processing, harmonizing years |
| **Power BI**    | Dashboard creation and visual analysis    |
| **Excel/CSV**   | Initial data format for inpatient and info|
| **SQLite**      | Original format of outpatient data        |
| **ICD API**     | Reference for ICD10 codes and chapters    |

---

## Setup Instructions

1. Import CSV and SQLite tables into SQL Server via SSMS.
2. Harmonize and clean the data using SQL scripts or Python (Jupyter).
3. Load harmonized CSVs into Power BI:
    - `harmonized_inpatient.csv`
    - `harmonized_outpatient.csv`
    - `icd10_ranges.csv`
4. Build visualizations per objective.

---

## Visualizations Delivered

- Time series trends by APC and year
- Geographical state-wise affordability
- Provider-wise Medicare payment rankings
- ICD10 category frequency dashboard
- Additional exploratory insights (e.g. payment efficiency vs mortality count)

---

## Source and Acknowledgements

This assessment and all data provided originated from:

**Savannah Informatics – Data Analyst Technical Assessment**  
**Nairobi, Kenya – Full Time Position (Junior to Mid-Level)**  

- 5th Floor, One Padmore Place, off George Padmore Road  
- P.O. Box 5980-00200, Nairobi, Kenya  
- +254 790 360 360  
- info@savannahinformatics.com  
- [www.savannahinformatics.com](http://www.savannahinformatics.com)

---

## License

This work is based on a private technical challenge. Redistribution or commercial use without permission from Savannah Informatics is **prohibited**.

---

## Author

**Benedict Ouma Ogutu**  
- bogutu027@gmail.com  
- [LinkedIn](https://www.linkedin.com/in/benedict-ogutu-8baa89367)  
- [GitHub](https://github.com/BenedictOuma)