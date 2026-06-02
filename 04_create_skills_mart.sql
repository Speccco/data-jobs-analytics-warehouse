-- Step 4: Mart - Create skills demand mart
DROP SCHEMA IF EXISTS skills_mart CASCADE;
CREATE SCHEMA skills_mart;
SELECT '=== Loading Skills Dim for Skills Mart ===' AS info;
CREATE TABLE skills_mart.dim_skills (
    skill_id INTEGER PRIMARY KEY,
    skills VARCHAR,
    type VARCHAR
);
INSERT INTO skills_mart.dim_skills (skill_id, skills, type)
SELECT skill_id,
    skills,
    type
FROM skills_dim;
SELECT '=== Loading Date Dim for Skills Mart ===' AS info;
CREATE TABLE skills_mart.dim_date_month(
    month_start_date DATE PRIMARY KEY,
    year INTEGER,
    month INTEGER,
    quarter INTEGER,
    quarter_name VARCHAR,
    year_quarter VARCHAR
);
INSERT INTO skills_mart.dim_date_month (
        month_start_date,
        year,
        month,
        quarter,
        quarter_name,
        year_quarter
    )
SELECT DISTINCT DATE_TRUNC('month', job_posted_date)::DATE AS month_start_date,
    EXTRACT(
        YEAR
        FROM job_posted_date
    ) AS year,
    EXTRACT(
        MONTH
        FROM job_posted_date
    ) AS month,
    EXTRACT(
        QUARTER
        FROM job_posted_date
    ) AS quarter,
    'Q-' || EXTRACT(
        QUARTER
        FROM job_posted_date
    )::VARCHAR AS quarter_name,
    EXTRACT(
        YEAR
        FROM job_posted_date
    )::VARCHAR || '-Q' || EXTRACT(
        QUARTER
        FROM job_posted_date
    )::VARCHAR AS year_quarter
FROM job_postings_fact
ORDER BY month_start_date;
SELECT '=== Loading Skill Demand Fact for Skills Mart ===' AS info;
CREATE TABLE skills_mart.fact_skill_demand_monthly (
    skill_id INTEGER,
    month_start_date DATE,
    job_title_short VARCHAR,
    postings_count INTEGER,
    remote_postings_count INTEGER,
    health_insurance_postings_count INTEGER,
    no_degree_postings_count INTEGER,
    PRIMARY KEY(skill_id, month_start_date, job_title_short),
    FOREIGN KEY(skill_id) REFERENCES skills_mart.dim_skills(skill_id),
    FOREIGN KEY(month_start_date) REFERENCES skills_mart.dim_date_month(month_start_date)
);
INSERT INTO skills_mart.fact_skill_demand_monthly(
        skill_id,
        month_start_date,
        job_title_short,
        postings_count,
        remote_postings_count,
        health_insurance_postings_count,
        no_degree_postings_count
    )
SELECT sjd.skill_id,
    DATE_TRUNC('month', job_posted_date)::DATE AS month_start_date,
    jpf.job_title_short,
    COUNT(*) AS postings_count,
    COUNT(*) FILTER (
        WHERE job_work_from_home = 1
    ) AS remote_postings_count,
    COUNT(*) FILTER (
        WHERE job_health_insurance = 1
    ) AS health_insurance_postings_count,
    COUNT(*) FILTER (
        WHERE job_no_degree_mention = 1
    ) AS no_degree_postings_count
FROM job_postings_fact AS jpf
    INNER JOIN skills_job_dim AS sjd ON jpf.job_id = sjd.job_id
WHERE jpf.job_posted_date IS NOT NULL
GROUP BY ALL
ORDER BY skill_id,
    month_start_date,
    job_title_short;
-- Verify mart was created
SELECT 'Skill Dimension' AS table_name,
    COUNT(*) as record_count
FROM skills_mart.dim_skills
UNION ALL
SELECT 'Date Month Dimension',
    COUNT(*)
FROM skills_mart.dim_date_month
UNION ALL
SELECT 'Skill Demand Fact',
    COUNT(*)
FROM skills_mart.fact_skill_demand_monthly;
-- Show sample data from each table
SELECT '=== Skill Dimension Sample ===' AS info;
SELECT *
FROM skills_mart.dim_skills
LIMIT 10;
SELECT '=== Date Month Dimension Sample ===' AS info;
SELECT *
FROM skills_mart.dim_date_month
ORDER BY month_start_date DESC
LIMIT 10;
SELECT '=== Skill Demand Fact Sample ===' AS info;
SELECT fdsm.skill_id,
    ds.skills,
    ds.type AS skill_type,
    fdsm.job_title_short,
    fdsm.month_start_date,
    fdsm.postings_count,
    fdsm.remote_postings_count,
    fdsm.health_insurance_postings_count,
    fdsm.no_degree_postings_count,
    -- Calculate derived metrics (ratios) from additive measures
    CASE
        WHEN fdsm.postings_count > 0 THEN fdsm.remote_postings_count::DOUBLE / fdsm.postings_count
        ELSE 0.0
    END AS remote_share
FROM skills_mart.fact_skill_demand_monthly fdsm
    JOIN skills_mart.dim_skills ds ON fdsm.skill_id = ds.skill_id
ORDER BY fdsm.postings_count DESC,
    fdsm.month_start_date DESC
LIMIT 10;