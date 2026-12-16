select
    se_rung,
    any_value(se_rung_label)                                                  as se_rung_label,
    count(*)                                                                  as postings,
    count(distinct company)                                                   as companies,
    approx_quantiles(min_years_experience, 100)[offset(50)]                   as median_min_years_experience,
    approx_quantiles(min_years_managing, 100)[offset(50)]                     as median_min_years_managing,
    round(approx_quantiles((salary_min_usd + salary_max_usd) / 2, 100)[offset(50)], -3) as median_salary_midpoint_usd,
    countif(salary_min_usd is not null)                                       as postings_with_salary,
    round(100 * avg(cast(skill_hiring_coaching as int64)), 1)                 as pct_hiring_coaching,
    round(100 * avg(cast(skill_forecasting_metrics as int64)), 1)             as pct_forecasting_metrics,
    round(100 * avg(cast(skill_executive_presence as int64)), 1)              as pct_executive_presence,
    round(100 * avg(cast(skill_ai_ml as int64)), 1)                           as pct_ai_ml,
    round(100 * avg(cast(mba_mentioned as int64)), 1)                         as pct_mention_mba
from {{ ref('stg_se_job_postings') }}
group by se_rung