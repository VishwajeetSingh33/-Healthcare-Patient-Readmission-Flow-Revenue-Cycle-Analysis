-- ============================================================================
-- Healthcare Patient Readmission, Flow & Revenue Cycle Analysis
-- SQL Script (T-SQL / MS SQL Server Express Compatible)
-- Author: Vishwajeet Singh
-- Dataset: Healthcare_Patient_Data.xlsx (8,000 encounters, 6 departments)
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. SCHEMA DEFINITION & AUDIT
-- ----------------------------------------------------------------------------
/*
CREATE TABLE patient_encounters (
    encounter_id        VARCHAR(20) PRIMARY KEY,
    patient_id          VARCHAR(20),
    admission_date      DATE,
    discharge_date      DATE,
    department          VARCHAR(50),
    primary_diagnosis   VARCHAR(80),
    age_group           VARCHAR(20),
    gender              VARCHAR(15),
    admission_type      VARCHAR(20),
    length_of_stay_days INT,
    total_charges_usd   DECIMAL(12, 2),
    insurance_type      VARCHAR(30),
    readmitted_30_days  VARCHAR(5),
    satisfaction_score  DECIMAL(3, 1) NULL
);
*/

SELECT COUNT(*) AS total_encounters,
       COUNT(DISTINCT patient_id) AS unique_patients
FROM patient_encounters;


-- ----------------------------------------------------------------------------
-- 2. DATA CLEANING & STANDARDIZATION
-- ----------------------------------------------------------------------------
-- Audit inconsistent gender labels ('M', 'F', 'Male', 'Female')
SELECT gender, COUNT(*) AS record_count
FROM patient_encounters
GROUP BY gender;

-- Standardize gender values
UPDATE patient_encounters
SET gender = CASE
    WHEN UPPER(TRIM(gender)) IN ('M', 'MALE') THEN 'Male'
    WHEN UPPER(TRIM(gender)) IN ('F', 'FEMALE') THEN 'Female'
    ELSE gender
END;

-- Audit missing satisfaction scores
SELECT
    department,
    COUNT(*) AS total_rows,
    SUM(CASE WHEN satisfaction_score IS NULL THEN 1 ELSE 0 END) AS missing_satisfaction
FROM patient_encounters
GROUP BY department
ORDER BY missing_satisfaction DESC;


-- ----------------------------------------------------------------------------
-- 3. EXECUTIVE HEALTHCARE KPIs
-- ----------------------------------------------------------------------------
SELECT
    COUNT(*) AS total_encounters,
    COUNT(DISTINCT patient_id) AS unique_patients,
    CAST(SUM(total_charges_usd) / 1000000.0 AS DECIMAL(10, 2)) AS total_billing_millions,
    CAST(AVG(total_charges_usd) AS DECIMAL(10, 2)) AS avg_charge_per_encounter,
    CAST(AVG(CAST(length_of_stay_days AS FLOAT)) AS DECIMAL(5, 2)) AS avg_length_of_stay_days,
    CAST(SUM(CASE WHEN readmitted_30_days = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5, 2)) AS readmission_rate_pct,
    CAST(AVG(satisfaction_score) AS DECIMAL(4, 2)) AS avg_satisfaction_score
FROM patient_encounters;


-- ----------------------------------------------------------------------------
-- 4. CLINICAL & OPERATIONAL SEGMENTATION
-- ----------------------------------------------------------------------------

-- A. Department Performance & Readmission Risk
SELECT
    department,
    COUNT(*) AS encounters,
    CAST(SUM(total_charges_usd) AS DECIMAL(14, 2)) AS total_charges,
    CAST(AVG(total_charges_usd) AS DECIMAL(10, 2)) AS avg_charges,
    CAST(AVG(CAST(length_of_stay_days AS FLOAT)) AS DECIMAL(5, 2)) AS avg_los_days,
    SUM(CASE WHEN readmitted_30_days = 'Yes' THEN 1 ELSE 0 END) AS readmitted_count,
    CAST(SUM(CASE WHEN readmitted_30_days = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5, 2)) AS readmission_rate_pct,
    CAST(AVG(satisfaction_score) AS DECIMAL(4, 2)) AS avg_satisfaction
FROM patient_encounters
GROUP BY department
ORDER BY readmission_rate_pct DESC;

-- B. Admission Type Impact (Emergency vs. Urgent vs. Elective)
SELECT
    admission_type,
    COUNT(*) AS encounters,
    CAST(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER () AS DECIMAL(5, 2)) AS volume_share_pct,
    CAST(AVG(CAST(length_of_stay_days AS FLOAT)) AS DECIMAL(5, 2)) AS avg_los_days,
    CAST(SUM(CASE WHEN readmitted_30_days = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5, 2)) AS readmission_rate_pct,
    CAST(AVG(total_charges_usd) AS DECIMAL(10, 2)) AS avg_charges
FROM patient_encounters
GROUP BY admission_type
ORDER BY readmission_rate_pct DESC;

-- C. Age Group Risk Stratification
SELECT
    age_group,
    COUNT(*) AS encounters,
    CAST(AVG(CAST(length_of_stay_days AS FLOAT)) AS DECIMAL(5, 2)) AS avg_los_days,
    CAST(SUM(CASE WHEN readmitted_30_days = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5, 2)) AS readmission_rate_pct,
    CAST(AVG(total_charges_usd) AS DECIMAL(10, 2)) AS avg_charges
FROM patient_encounters
GROUP BY age_group
ORDER BY age_group;

-- D. Insurance Payer Mix & Revenue Cycle
SELECT
    insurance_type,
    COUNT(*) AS encounters,
    CAST(SUM(total_charges_usd) AS DECIMAL(14, 2)) AS total_charges,
    CAST(SUM(total_charges_usd) * 100.0 / SUM(SUM(total_charges_usd)) OVER () AS DECIMAL(5, 2)) AS revenue_share_pct,
    CAST(AVG(total_charges_usd) AS DECIMAL(10, 2)) AS avg_charges,
    CAST(SUM(CASE WHEN readmitted_30_days = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5, 2)) AS readmission_rate_pct
FROM patient_encounters
GROUP BY insurance_type
ORDER BY total_charges DESC;


-- ----------------------------------------------------------------------------
-- 5. ADVANCED WINDOW FUNCTIONS & COHORT QUERIES
-- ----------------------------------------------------------------------------

-- Highest-Risk Diagnoses Ranked Within Each Department
WITH diag_risk AS (
    SELECT
        department,
        primary_diagnosis,
        COUNT(*) AS encounters,
        CAST(SUM(CASE WHEN readmitted_30_days = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5, 2)) AS readmission_rate_pct,
        CAST(AVG(total_charges_usd) AS DECIMAL(10, 2)) AS avg_charges,
        DENSE_RANK() OVER (
            PARTITION BY department
            ORDER BY SUM(CASE WHEN readmitted_30_days = 'Yes' THEN 1 ELSE 0 END) * 1.0 / COUNT(*) DESC
        ) AS risk_rank
    FROM patient_encounters
    GROUP BY department, primary_diagnosis
)
SELECT
    department,
    risk_rank,
    primary_diagnosis,
    encounters,
    readmission_rate_pct,
    avg_charges
FROM diag_risk
ORDER BY department, risk_rank;

-- Monthly Admission Volume & Cumulative Revenue Trend
WITH monthly_metrics AS (
    SELECT
        FORMAT(admission_date, 'yyyy-MM') AS admission_month,
        COUNT(*) AS encounters,
        CAST(SUM(total_charges_usd) AS DECIMAL(14, 2)) AS monthly_revenue,
        CAST(SUM(CASE WHEN readmitted_30_days = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5, 2)) AS readmission_rate_pct
    FROM patient_encounters
    GROUP BY FORMAT(admission_date, 'yyyy-MM')
)
SELECT
    admission_month,
    encounters,
    monthly_revenue,
    readmission_rate_pct,
    SUM(monthly_revenue) OVER (ORDER BY admission_month) AS cumulative_revenue
FROM monthly_metrics
ORDER BY admission_month;
