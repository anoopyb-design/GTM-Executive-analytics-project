select
    person_id,
    full_name,
    target_role_category,
    current_title,
    current_function,
    current_seniority_level,
    in_scope,
    current_company_id,
    current_role_start,
    highest_degree,
    has_mba,
    has_technical_degree,
    education_disclosed,
    se_peak_rung,          -- highest SE rung reached (blank = never in SE)
    se_role_type,
    dataset,               -- 'gtm_sec' or 'se_research'
    source_type,
    source_url
from {{ source('raw', 'se_and_gtm_data') }}
where _file = 'people.csv'