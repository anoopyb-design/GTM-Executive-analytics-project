with last_se as (
    select person_id, max(start_dt) as last_se_leader_start
    from {{ ref('int_roles_enriched') }}
    where se_rung >= 5 and start_dt is not null
    group by person_id
),

next_role as (
    select
        r.person_id, r.raw_title, r.job_function, r.goal_family,
        row_number() over (partition by r.person_id order by r.start_dt) as rn
    from {{ ref('int_roles_enriched') }} r
    join last_se l on l.person_id = r.person_id
    where r.start_dt > l.last_se_leader_start
      and r.se_rung is null
)

select
    coalesce(n.goal_family, n.job_function, 'Still in SE / not disclosed') as next_move,
    count(*)                                                               as se_leaders,
    string_agg(n.raw_title, ' | ' limit 5)                                 as example_titles
from last_se l
left join next_role n on n.person_id = l.person_id and n.rn = 1
group by 1