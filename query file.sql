/* ==========================================================================
   HEALTHCARE ANALYTICS  |  MySQL
   Tables: patients, doctors, departments, admissions, treatment, billing

   Run order:
     PART 1  Setup
     PART 2  Explore the data
     PART 3  Fix column types + check duplicates
     PART 4  Primary keys
     PART 5  Check orphan records, then add foreign keys
     PART 6  Data quality checks
     PART 7  Analysis (basic KPIs, group by, joins, case when, dates, ranking)

   ========================================================================== */


/* ==========================================================================
   PART 1: SETUP
   ========================================================================== */

CREATE DATABASE IF NOT EXISTS Healthcare_Analytics;
USE Healthcare_Analytics;


/* ==========================================================================
   PART 2: EXPLORE THE DATA
   ========================================================================== */

-- 2.1 Tables available
SHOW TABLES;

-- 2.2 Record count per table
SELECT 'patients'    AS table_name, COUNT(*) AS records FROM patients
UNION ALL 
SELECT 'doctors', COUNT(*) FROM doctors
UNION ALL 
SELECT 'departments', COUNT(*) FROM departments
UNION ALL 
SELECT 'admissions', COUNT(*) FROM admissions
UNION ALL 
SELECT 'treatment', COUNT(*) FROM treatment
UNION ALL 
SELECT 'billing', COUNT(*) FROM billing;

-- 2.3 Sample rows (5 per table)
SELECT * FROM patients    LIMIT 5;
SELECT * FROM doctors     LIMIT 5;
SELECT * FROM departments LIMIT 5;
SELECT * FROM admissions  LIMIT 5;
SELECT * FROM treatment   LIMIT 5;
SELECT * FROM billing     LIMIT 5;

-- 2.4 Table structure
DESCRIBE patients;
DESCRIBE doctors;
DESCRIBE departments;
DESCRIBE admissions;
DESCRIBE treatment;
DESCRIBE billing;


/* ==========================================================================
   PART 3: FIX COLUMN TYPES + CHECK DUPLICATES
   ========================================================================== */

-- 3.1 Standardise ID column types
ALTER TABLE patients    MODIFY patient_id    VARCHAR(50) NOT NULL;

ALTER TABLE doctors     MODIFY doctor_id     VARCHAR(50) NOT NULL,
                        MODIFY department_id INT         NOT NULL;
                        
ALTER TABLE departments MODIFY department_id INT         NOT NULL;

ALTER TABLE admissions  MODIFY admission_id  VARCHAR(50) NOT NULL,
                        MODIFY patient_id    VARCHAR(50) NOT NULL,
                        MODIFY doctor_id     VARCHAR(50) NOT NULL,
                        MODIFY department_id INT         NOT NULL;
                        
ALTER TABLE treatment   MODIFY admission_id  VARCHAR(50) NOT NULL;

ALTER TABLE billing     MODIFY bill_id       VARCHAR(50) NOT NULL,
                        MODIFY admission_id  VARCHAR(50) NOT NULL;

-- 3.2 Duplicate IDs 
SELECT 'patients' AS table_name, patient_id AS id, COUNT(*) AS cnt FROM patients  GROUP BY patient_id HAVING COUNT(*) > 1
UNION ALL
SELECT 'doctors', doctor_id, COUNT(*) FROM doctors GROUP BY doctor_id HAVING COUNT(*) > 1
UNION ALL
SELECT 'departments', department_id, COUNT(*)  FROM departments GROUP BY department_id HAVING COUNT(*) > 1
UNION ALL
SELECT 'admissions',  admission_id, COUNT(*) FROM admissions  GROUP BY admission_id  HAVING COUNT(*) > 1
UNION ALL
SELECT 'treatment',  admission_id, COUNT(*) FROM treatment   GROUP BY admission_id  HAVING COUNT(*) > 1
UNION ALL
SELECT 'billing', bill_id, COUNT(*)  FROM billing  GROUP BY bill_id  HAVING COUNT(*) > 1;


/* ==========================================================================
   PART 4: PRIMARY KEYS
   ========================================================================== */

ALTER TABLE patients    ADD PRIMARY KEY (patient_id);
ALTER TABLE departments ADD PRIMARY KEY (department_id);
ALTER TABLE doctors     ADD PRIMARY KEY (doctor_id);
ALTER TABLE admissions  ADD PRIMARY KEY (admission_id);
ALTER TABLE treatment   ADD PRIMARY KEY (admission_id);
ALTER TABLE billing     ADD PRIMARY KEY (bill_id);

-- Verify
SHOW KEYS FROM patients    WHERE Key_name = 'PRIMARY';
SHOW KEYS FROM doctors     WHERE Key_name = 'PRIMARY';
SHOW KEYS FROM departments WHERE Key_name = 'PRIMARY';
SHOW KEYS FROM admissions  WHERE Key_name = 'PRIMARY';
SHOW KEYS FROM treatment   WHERE Key_name = 'PRIMARY';
SHOW KEYS FROM billing     WHERE Key_name = 'PRIMARY';


/* ==========================================================================
   PART 5: FOREIGN KEYS
   ========================================================================== */

-- 5.1 Orphan check 
SELECT 'doctors -> departments' AS relationship, COUNT(*) AS orphans
FROM doctors d LEFT JOIN departments dp ON d.department_id = dp.department_id
WHERE dp.department_id IS NULL
UNION ALL
SELECT 'admissions -> patients', COUNT(*)
FROM admissions a LEFT JOIN patients p ON a.patient_id = p.patient_id
WHERE p.patient_id IS NULL
UNION ALL
SELECT 'admissions -> doctors', COUNT(*)
FROM admissions a LEFT JOIN doctors d ON a.doctor_id = d.doctor_id
WHERE d.doctor_id IS NULL
UNION ALL
SELECT 'admissions -> departments', COUNT(*)
FROM admissions a LEFT JOIN departments dp ON a.department_id = dp.department_id
WHERE dp.department_id IS NULL
UNION ALL
SELECT 'treatment -> admissions', COUNT(*)
FROM treatment t LEFT JOIN admissions a ON t.admission_id = a.admission_id
WHERE a.admission_id IS NULL
UNION ALL
SELECT 'billing -> admissions', COUNT(*)
FROM billing b LEFT JOIN admissions a ON b.admission_id = a.admission_id
WHERE a.admission_id IS NULL;

-- 5.2 Add foreign keys
ALTER TABLE doctors
    ADD CONSTRAINT fk_doctors_department
    FOREIGN KEY (department_id) REFERENCES departments(department_id);

ALTER TABLE admissions
    ADD CONSTRAINT fk_admissions_patient
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
    ADD CONSTRAINT fk_admissions_doctor
    FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id),
    ADD CONSTRAINT fk_admissions_department
    FOREIGN KEY (department_id) REFERENCES departments(department_id);

ALTER TABLE treatment
    ADD CONSTRAINT fk_treatment_admission
    FOREIGN KEY (admission_id) REFERENCES admissions(admission_id);

ALTER TABLE billing
    ADD CONSTRAINT fk_billing_admission
    FOREIGN KEY (admission_id) REFERENCES admissions(admission_id);


/* ==========================================================================
   PART 6: DATA QUALITY CHECKS
   ========================================================================== */

-- 6.1 NULL values in key columns
SELECT
    SUM(patient_id   IS NULL) AS null_patient_id,
    SUM(patient_name IS NULL) AS null_patient_name,
    SUM(age IS NULL) AS null_age,
    SUM(gender IS NULL) AS null_gender
FROM patients;

SELECT
    SUM(doctor_id IS NULL) AS null_doctor_id,
    SUM(doctor_name IS NULL) AS null_doctor_name,
    SUM(department_id IS NULL) AS null_department_id
FROM doctors;

SELECT
    SUM(admission_id  IS NULL) AS null_admission_id,
    SUM(patient_id IS NULL) AS null_patient_id,
    SUM(doctor_id IS NULL) AS null_doctor_id,
    SUM(department_id IS NULL) AS null_department_id
FROM admissions;

SELECT
    SUM(bill_id  IS NULL) AS null_bill_id,
    SUM(admission_id  IS NULL) AS null_admission_id,
    SUM(total_bill   IS NULL) AS null_total_bill
FROM billing;

-- 6.2 Admission date later than discharge date
SELECT admission_id, admission_date, discharge_date
FROM admissions
WHERE STR_TO_DATE(admission_date, '%Y-%m-%d') > STR_TO_DATE(discharge_date, '%Y-%m-%d');

-- 6.3 total_bill does not equal the sum of its charges
SELECT
    bill_id,
    total_bill,
    ROUND(room_charges + doctor_charges + treatment_charges + other_charges, 2) AS calculated_total
FROM billing
WHERE ROUND(total_bill, 2) <> ROUND(room_charges + doctor_charges + treatment_charges + other_charges, 2);

-- 6.4 outstanding_amount does not equal total - insurance - patient payment
SELECT
    bill_id,
    total_bill,
    insurance_amount,
    patient_payment,
    outstanding_amount,
    (total_bill - insurance_amount - patient_payment) AS calculated_outstanding
FROM billing
WHERE ABS(outstanding_amount - (total_bill - insurance_amount - patient_payment)) > 0.01;


/* ==========================================================================
   PART 7: ANALYSIS
   ========================================================================== */

/* --------------------------------------------------------------------------
   7.1 BASIC KPIs
   -------------------------------------------------------------------------- */

-- Q1-Q4: Totals in one view
SELECT
    (SELECT COUNT(*) FROM patients)    AS total_patients,
    (SELECT COUNT(*) FROM doctors)     AS total_doctors,
    (SELECT COUNT(*) FROM departments) AS total_departments,
    (SELECT COUNT(*) FROM admissions)  AS total_admissions;

-- Q5: Total hospital revenue
SELECT ROUND(SUM(total_bill), 2) AS total_revenue
FROM billing;

-- Q6: Average treatment cost
SELECT ROUND(AVG(treatment_cost), 2) AS average_treatment_cost
FROM treatment;


/* --------------------------------------------------------------------------
   7.2 GROUP BY ANALYSIS
   -------------------------------------------------------------------------- */

-- Q7: Admissions by department
SELECT
    d.department_id,
    d.department_name,
    COUNT(a.admission_id) AS total_admissions
FROM admissions a
JOIN departments d ON a.department_id = d.department_id
GROUP BY d.department_id, d.department_name
ORDER BY total_admissions DESC;

-- Q8: Admissions by admission type
SELECT admission_type, COUNT(*) AS total_admissions
FROM admissions
GROUP BY admission_type
ORDER BY total_admissions DESC;

-- Q9: Patients by gender
SELECT gender, COUNT(*) AS total_patients
FROM patients
GROUP BY gender
ORDER BY total_patients DESC;

-- Q10: Cases by diagnosis
SELECT diagnosis, COUNT(*) AS total_cases
FROM treatment
GROUP BY diagnosis
ORDER BY total_cases DESC;

-- Q11: Cases by severity
SELECT severity, COUNT(*) AS total_cases
FROM treatment
GROUP BY severity
ORDER BY total_cases DESC;


/* --------------------------------------------------------------------------
   7.3 JOIN ANALYSIS
   (grouped by ID + name, so two doctors/departments with the same name are
   never merged)
   -------------------------------------------------------------------------- */

-- Q12: Revenue by department
SELECT
    d.department_id,
    d.department_name,
    ROUND(SUM(b.total_bill), 2) AS total_revenue
FROM billing b
JOIN admissions a  ON b.admission_id = a.admission_id
JOIN departments d ON a.department_id = d.department_id
GROUP BY d.department_id, d.department_name
ORDER BY total_revenue DESC;

-- Q13: Admissions by doctor
SELECT
    dr.doctor_id,
    dr.doctor_name,
    COUNT(a.admission_id) AS total_admissions
FROM doctors dr
JOIN admissions a ON dr.doctor_id = a.doctor_id
GROUP BY dr.doctor_id, dr.doctor_name
ORDER BY total_admissions DESC;

-- Q14: Revenue by doctor
SELECT
    dr.doctor_id,
    dr.doctor_name,
    ROUND(SUM(b.total_bill), 2) AS total_revenue
FROM doctors dr
JOIN admissions a ON dr.doctor_id = a.doctor_id
JOIN billing b    ON a.admission_id = b.admission_id
GROUP BY dr.doctor_id, dr.doctor_name
ORDER BY total_revenue DESC;

-- Q15: Treatment cost by diagnosis
SELECT
    diagnosis,
    ROUND(SUM(treatment_cost), 2) AS total_treatment_cost,
    ROUND(AVG(treatment_cost), 2) AS average_treatment_cost
FROM treatment
GROUP BY diagnosis
ORDER BY total_treatment_cost DESC;

-- Q16: Diagnosis cases by department
SELECT
    d.department_name,
    t.diagnosis,
    COUNT(*) AS total_cases
FROM treatment t
JOIN admissions a  ON t.admission_id = a.admission_id
JOIN departments d ON a.department_id = d.department_id
GROUP BY d.department_name, t.diagnosis
ORDER BY d.department_name, total_cases DESC;


/* --------------------------------------------------------------------------
   7.4 CASE WHEN ANALYSIS
   -------------------------------------------------------------------------- */

-- Q17: Patients by age group (sorted by age, not by count)
SELECT
    CASE
        WHEN age < 18 THEN 'Below 18'
        WHEN age BETWEEN 18 AND 30 THEN '18-30'
        WHEN age BETWEEN 31 AND 45 THEN '31-45'
        WHEN age BETWEEN 46 AND 60 THEN '46-60'
        ELSE '60+'
    END AS age_group,
    COUNT(*) AS total_patients
FROM patients
GROUP BY age_group
ORDER BY MIN(age);

-- Q18: Payment status analysis
SELECT
    payment_status,
    COUNT(*)                    AS total_bills,
    ROUND(SUM(total_bill), 2)   AS total_billing
FROM billing
GROUP BY payment_status
ORDER BY total_billing DESC;

-- Q19: Treatment cost by severity
SELECT
    severity,
    COUNT(*)                      AS total_cases,
    ROUND(AVG(treatment_cost), 2) AS average_cost,
    ROUND(SUM(treatment_cost), 2) AS total_cost
FROM treatment
GROUP BY severity
ORDER BY total_cost DESC;


/* --------------------------------------------------------------------------
   7.5 DATE ANALYSIS
   -------------------------------------------------------------------------- */

-- Q20: Monthly admissions
SELECT
    DATE_FORMAT(STR_TO_DATE(admission_date, '%Y-%m-%d'), '%Y-%m') AS admission_month,
    COUNT(*) AS total_admissions
FROM admissions
GROUP BY admission_month
ORDER BY admission_month;

-- Q21: Monthly revenue
SELECT
    DATE_FORMAT(STR_TO_DATE(a.admission_date, '%Y-%m-%d'), '%Y-%m') AS admission_month,
    ROUND(SUM(b.total_bill), 2) AS monthly_revenue
FROM admissions a
JOIN billing b ON a.admission_id = b.admission_id
GROUP BY admission_month
ORDER BY admission_month;

-- Q22: Average length of stay (days)
SELECT
    ROUND(AVG(DATEDIFF(
        STR_TO_DATE(discharge_date, '%Y-%m-%d'),
        STR_TO_DATE(admission_date, '%Y-%m-%d')
    )), 2) AS average_length_of_stay
FROM admissions
WHERE admission_date  IS NOT NULL
  AND discharge_date  IS NOT NULL;


/* --------------------------------------------------------------------------
   7.6 RANKING (CTE + WINDOW FUNCTIONS)
   DENSE_RANK keeps ties together, so a "top 5" can return more than 5 rows
   if doctors share the same count.
   -------------------------------------------------------------------------- */

-- Q23: Top 5 doctors by admissions
WITH doctor_admissions AS (
    SELECT
        dr.doctor_id,
        dr.doctor_name,
        COUNT(a.admission_id) AS total_admissions
    FROM doctors dr
    JOIN admissions a ON dr.doctor_id = a.doctor_id
    GROUP BY dr.doctor_id, dr.doctor_name
),
ranked AS (
    SELECT
        doctor_id,
        doctor_name,
        total_admissions,
        DENSE_RANK() OVER (ORDER BY total_admissions DESC) AS admission_rank
    FROM doctor_admissions
)
SELECT doctor_name, total_admissions, admission_rank
FROM ranked
WHERE admission_rank <= 5
ORDER BY admission_rank, doctor_name;

-- Q24: Department revenue ranking
WITH department_revenue AS (
    SELECT
        d.department_id,
        d.department_name,
        SUM(b.total_bill) AS total_revenue
    FROM departments d
    JOIN admissions a ON d.department_id = a.department_id
    JOIN billing b    ON a.admission_id = b.admission_id
    GROUP BY d.department_id, d.department_name
)
SELECT
    department_name,
    ROUND(total_revenue, 2) AS total_revenue,
    DENSE_RANK() OVER (ORDER BY total_revenue DESC) AS revenue_rank
FROM department_revenue
ORDER BY revenue_rank;

-- Q25: Doctor revenue ranking
WITH doctor_revenue AS (
    SELECT
        dr.doctor_id,
        dr.doctor_name,
        SUM(b.total_bill) AS total_revenue
    FROM doctors dr
    JOIN admissions a ON dr.doctor_id = a.doctor_id
    JOIN billing b    ON a.admission_id = b.admission_id
    GROUP BY dr.doctor_id, dr.doctor_name
)
SELECT
    doctor_name,
    ROUND(total_revenue, 2) AS total_revenue,
    DENSE_RANK() OVER (ORDER BY total_revenue DESC) AS revenue_rank
FROM doctor_revenue
ORDER BY revenue_rank;