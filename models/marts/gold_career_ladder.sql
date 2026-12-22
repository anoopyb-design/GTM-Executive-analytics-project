-- Typical years spent at each level, per goal. Uses goal-specific data where there are
-- at least 10 examples, otherwise falls back to all executives.
with goal_people as (
    select person_id, 'Head of SE' as goal
    from {{ ref('stg_people') }}
    where coalesce(se_peak_rung, 0) >= 5
    union distinct
    select distinct person_id, 'Head of GTM'
    from {{ ref('int_roles_enriched') }}
    where goal_family = 'Head of GTM'
),

measured as (
    select * from {{ ref('int_roles_enriched') }}
    where tenure_months is not null and not is_current and seniority_level between 1 and 6
),

pooled as (
    select seniority_level, count(*) as n_all,
           approx_quantiles(tenure_months, 100)[offset(50)] as median_months_all
    from measured group by 1
),

by_goal as (
    select g.goal, m.seniority_level, count(*) as n_goal,
           approx_quantiles(m.tenure_months, 100)[offset(50)] as median_months_goal
    from goal_people g join measured m on m.person_id = g.person_id
    group by 1, 2
),

labels as (
    select seniority_level, any_value(seniority_label) as seniority_label
    from {{ ref('stg_title_mapping') }}
    where seniority_level between 1 and 6
    group by 1
)

select
    goals.goal,
    p.seniority_level,
    l.seniority_label,
    coalesce(b.n_goal, 0)                                                         as roles_measured_for_goal,
    round(b.median_months_goal / 12, 2)                                           as median_years_goal,
    p.n_all                                                                       as roles_measured_all,
    round(p.median_months_all / 12, 2)                                            as median_years_all,
    round(if(coalesce(b.n_goal, 0) >= 10, b.median_months_goal, p.median_months_all) / 12, 2) as median_years_used,
    if(coalesce(b.n_goal, 0) >= 10, 'goal-specific', 'all executives (fallback)') as source_used,
    case when if(coalesce(b.n_goal, 0) >= 10, b.n_goal, p.n_all) < 10 then 'low'
         when if(coalesce(b.n_goal, 0) >= 10, b.n_goal, p.n_all) < 30 then 'medium'
         else 'high' end                                                          as sample_reliability
from pooled p
cross join (select 'Head of SE' as goal union all select 'Head of GTM') goals
left join by_goal b on b.goal = goals.goal and b.seniority_level = p.seniority_level
join labels l       on l.seniority_level = p.seniority_level