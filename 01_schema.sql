-- ============================================================
-- Hospital Patient Admissions & Readmission Analysis
-- Database Schema
-- ============================================================

CREATE DATABASE IF NOT EXISTS hospital_analytics;
USE hospital_analytics;

DROP TABLE IF EXISTS admissions;
DROP TABLE IF EXISTS patients;

-- ------------------------------------------------------------
-- Dimension table: patients
-- ------------------------------------------------------------
CREATE TABLE patients (
    patient_id      VARCHAR(10)  PRIMARY KEY,
    patient_name    VARCHAR(100) NOT NULL,
    age             INT          NOT NULL,
    gender          VARCHAR(10)  NOT NULL,
    state           VARCHAR(50),
    city            VARCHAR(50),
    insurance_type  VARCHAR(30)
);

-- ------------------------------------------------------------
-- Fact table: admissions
-- ------------------------------------------------------------
CREATE TABLE admissions (
    admission_id                VARCHAR(10)  PRIMARY KEY,
    patient_id                  VARCHAR(10)  NOT NULL,
    admission_date               DATE         NOT NULL,
    discharge_date                DATE         NOT NULL,
    length_of_stay               INT,
    department                   VARCHAR(50),
    diagnosis                    VARCHAR(100),
    admission_type                VARCHAR(20),
    num_lab_procedures           INT,
    num_procedures                INT,
    num_medications               INT,
    prior_outpatient_visits      INT,
    prior_inpatient_visits       INT,
    prior_emergency_visits       INT,
    discharge_disposition        VARCHAR(50),
    total_cost_inr                DECIMAL(10,2),
    readmitted_within_30_days    VARCHAR(3),
    CONSTRAINT fk_patient
        FOREIGN KEY (patient_id) REFERENCES patients(patient_id)
);

CREATE INDEX idx_admissions_patient   ON admissions(patient_id);
CREATE INDEX idx_admissions_date      ON admissions(admission_date);
CREATE INDEX idx_admissions_dept      ON admissions(department);
CREATE INDEX idx_admissions_readmit   ON admissions(readmitted_within_30_days);
