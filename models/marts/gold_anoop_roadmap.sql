-- First leadership step: timed from job postings (years total minus years leading).
-- Later steps: typical years per level from gold_career_ladder.
with first_leadership as (
    select approx_quantiles(min_years_experience - min_years_managing, 100)[offset(50)]
               as years_before_first_leadership
    from {{ ref('stg_se_job_postings') }}
    where se_rung = 3 and min_years_experience > min_years_managing
),

my_experience as (
    select sum(date_diff(coalesce(end_date, current_date()), start_date, month)) / 12 as years_full_time
    from {{ ref('my_profile_roles') }}
    where role_type = 'full-time'
),

targets as (   -- Head of SE = VP level (4); Head of GTM = SVP/Head (5, growth co) or C-level (6, large co)
    select 'Head of SE' as goal, 4 as first_goal_level, 4 as max_level
    union all
    select 'Head of GTM', 5, 6
),

rungs as (
    select
        l.goal, l.seniority_level, l.seniority_label, l.median_years_used,
        l.source_used, l.sample_reliability, t.first_goal_level,
        greatest(fl.years_before_first_leadership - e.years_full_time, 0) as years_until_first_leadership
    from {{ ref('gold_career_ladder') }} l
    join targets t on t.goal = l.goal
    cross join first_leadership fl
    cross join my_experience e
    where l.seniority_level between 2 and t.max_level
),

projected as (
    select
        *,
        years_until_first_leadership
          + coalesce(sum(median_years_used) over (
                partition by goal order by seniority_level
                rows between unbounded preceding and 1 preceding), 0) as years_from_now
    from rungs
)

select
    goal,
    seniority_level                                                              as next_level,
    seniority_label,
    seniority_level >= first_goal_level                                          as is_goal_level,
    round(years_from_now, 1)                                                     as years_from_now,
    date_add(current_date(), interval cast(round(years_from_now * 12) as int64) month) as projected_start,
    median_years_used                                                            as typical_years_at_this_level,
    if(seniority_level = 2, 'job postings (Manager postings)', source_used)      as timing_source,
    if(seniority_level = 2, 'high', sample_reliability)                          as reliability,
    date_add(current_date(), interval cast(round(years_from_now * 12) as int64) month)
        <= date '{{ var("goal_date") }}'                                         as on_track_for_goal
from projected