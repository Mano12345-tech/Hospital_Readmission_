# 🏥 Hospital Patient Admissions & Readmission Analytics

An end-to-end healthcare analytics project that analyzes hospital admission
patterns and operational risk areas — built entirely using **MySQL** for
data modeling, storage, and analysis.

## 📌 Problem Statement

Hospitals lose significant revenue and face regulatory penalties due to
high **30-day readmission rates**. This project analyzes patient admission
data to answer:

- What is our overall 30-day readmission rate, and is it improving over time?
- Which departments and diagnoses drive the most readmissions?
- Which patient segments (age, insurance type) are highest risk?
- Where are we spending the most, and is that spend justified by outcomes?
- Which patients are "frequent flyers" who need proactive care management?

## 🗂️ Dataset

Synthetic hospital dataset modeled on real-world readmission datasets
(inspired by the structure of the [Hospital Readmissions dataset on Kaggle](https://www.kaggle.com/datasets/dubradave/hospital-readmissions)),
generated to closely mirror real hospital records while keeping patient
identities fictional.

- **3,000 patients** — demographics, insurance type, location
- **5,200 admissions** — department, diagnosis, length of stay, procedures,
  medications, cost, discharge disposition, and 30-day readmission flag

| File | Description |
|---|---|
| `data/patients.csv` | Patient dimension table |
| `data/admissions.csv` | Admission fact table |
| `data/hospital_admissions_flat.csv` | Pre-joined flat file (handy for quick exploration in Excel or any BI tool) |

> Want to use a real Kaggle dataset instead? Download
> [Hospital Readmissions](https://www.kaggle.com/datasets/dubradave/hospital-readmissions) or
> [30-Day Hospital Readmission Dataset](https://www.kaggle.com/datasets/guriya79/hospital),
> then adjust the column names in `sql/02_load_data.sql` to match.

## 🛠️ Tech Stack

- **MySQL 8.0** — schema design, data loading, and business-question SQL
  (joins, aggregations, `CASE` logic, and window functions like `RANK()`
  and running totals) for the entire analysis

## 📂 Project Structure

```
hospital_project/
├── data/
│   ├── patients.csv
│   ├── admissions.csv
│   └── hospital_admissions_flat.csv
├── sql/
│   ├── 01_schema.sql            # table creation
│   ├── 02_load_data.sql         # CSV → MySQL import
│   └── 03_analysis_queries.sql  # 12 business-question queries
└── README.md
```

## ⚙️ How to Run

1. **Set up the database**
   ```bash
   mysql -u root -p < sql/01_schema.sql
   ```
2. **Load the data** (edit file paths in the script first)
   ```bash
   mysql -u root -p --local-infile=1 < sql/02_load_data.sql
   ```
3. **Run the analysis queries**
   ```bash
   mysql -u root -p < sql/03_analysis_queries.sql
   ```
4. **Explore further** — each query in `sql/03_analysis_queries.sql` answers
   a specific business question and can be adapted, combined, or exported
   (`mysql ... > results.csv`) for reporting.

## 📈 Key Insights (sample findings from this dataset)

- Overall 30-day readmission rate: **~7.7%**
- Gynecology, Pulmonology, and Oncology show the highest readmission rates
- Stroke, Diabetes, and Leukemia patients have the highest per-diagnosis readmission risk
- Oncology and Orthopedics generate the highest average cost per admission
- A small group of "frequent flyer" patients account for a disproportionate share of admissions — strong candidates for a care-management program

## 🔮 Future Improvements

- Add a machine learning model (Python/scikit-learn) to predict readmission risk at discharge time
- Automate data refresh with a scheduled ETL pipeline
- Build out stored procedures / views in MySQL for recurring reports
- Add role-based database users so each department only has access to its own data

<hr />
<br />

# <div align="center">Don't forget to leave a star ⭐️</div>
