select
    posting_id,
    company,
    title,
    se_rung,
    se_rung_label,
    segment,
    location,
    posted_date,
    url,
    min_years_experience,
    min_years_managing,
    salary_min_usd,
    salary_max_usd,
    requires_bachelors,
    mba_mentioned,
    skill_sql, skill_python, skill_cloud_aws_azure_gcp, skill_data_platforms, skill_ai_ml,
    skill_security, skill_meddicc, skill_forecasting_metrics, skill_hiring_coaching,
    skill_executive_presence, skill_poc_demo
from {{ source('raw', 'se_and_gtm_data') }}
where _file = 'se_job_postings.csv'