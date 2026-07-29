-- ============================================================
-- Load CSV data into MySQL tables
-- Run this AFTER 01_schema.sql
--
-- NOTE: Update the file paths below to match where you saved
-- patients.csv and admissions.csv on your machine.
-- On Windows use double backslashes or forward slashes, e.g.
-- 'C:/hospital_project/data/patients.csv'
--
-- If you get a "secure-file-priv" error, either:
--   1) Move the CSVs into the folder shown by:
--      SHOW VARIABLES LIKE 'secure_file_priv';
--   2) Or simply use MySQL Workbench's
--      Table Data Import Wizard (right-click table -> Import Data)
--      which avoids this restriction entirely.
-- ============================================================

USE hospital_analytics;

LOAD DATA LOCAL INFILE 'data/patients.csv'
INTO TABLE patients
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(patient_id, patient_name, age, gender, state, city, insurance_type);

LOAD DATA LOCAL INFILE 'data/admissions.csv'
INTO TABLE admissions
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(admission_id, patient_id, admission_date, discharge_date, length_of_stay,
 department, diagnosis, admission_type, num_lab_procedures, num_procedures,
 num_medications, prior_outpatient_visits, prior_inpatient_visits,
 prior_emergency_visits, discharge_disposition, total_cost_inr,
 readmitted_within_30_days);

-- Quick sanity checks
SELECT COUNT(*) AS total_patients FROM patients;
SELECT COUNT(*) AS total_admissions FROM admissions;
