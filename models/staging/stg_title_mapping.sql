-- Raw title -> function, seniority, SE rung, and which of your two goals it counts toward.
select
    raw_title,
    std_title,
    function              as job_function,
    seniority_level,
    seniority_label,
    se_rung,
    se_rung_label,
    target_role_category,
    is_target_role,
    case
        when se_rung >= 5 then 'Head of SE'
        when seniority_level >= 5
         and regexp_contains(lower(raw_title),
             r'go-to-market|go to market|commercial officer|chief revenue officer|chief customer officer')
            then 'Head of GTM'
    end as goal_family
from {{ source('raw', 'se_and_gtm_data') }}
where _file = 'title_mapping.csv'