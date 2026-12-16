with hist as (
    select
        person_id,
        logical_or(job_function = 'Sales') as ever_in_sales,
        logical_or(se_rung is not null)    as ever_in_se
    from {{ ref('int_roles_enriched') }}
    group by person_id
)

select
    e.goal,
    count(*)                                                                     as people_who_reached_goal,
    approx_quantiles(date_diff(e.goal_start, e.first_dated_role, year), 100)[offset(50)] as median_years_visible_before_goal,
    round(100 * avg(cast(h.ever_in_sales as int64)), 1)                          as pct_ever_in_sales,
    round(100 * avg(cast(h.ever_in_se as int64)), 1)                             as pct_ever_in_se,
    countif(e.feeder_title is not null)                                          as people_with_known_feeder,
    round(100 * avg(cast(e.feeder_at_same_company as int64)), 1)                 as pct_promoted_internally,
    round(100 * safe_divide(countif(p.education_disclosed and p.has_mba),
                            countif(p.education_disclosed)), 1)                  as pct_mba,
    round(100 * safe_divide(countif(p.education_disclosed and p.has_technical_degree),
                            countif(p.education_disclosed)), 1)                  as pct_technical_degree,
    round(100 * safe_divide(countif(c.size_tier like 'Large%'), count(*)), 1)    as pct_first_reached_at_large_public_co,
    case when count(*) < 10 then 'low' when count(*) < 30 then 'medium' else 'high' end as sample_reliability
from {{ ref('int_goal_entries') }} e
join {{ ref('stg_people') }} p        on p.person_id = e.person_id
join hist h                           on h.person_id = e.person_id
left join {{ ref('stg_companies') }} c on c.company_id = e.goal_company_id
group by e.goal