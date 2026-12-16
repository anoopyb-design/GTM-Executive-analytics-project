with goal_roles as (
    select person_id, 'Head of SE' as goal, role_id, career_step, start_dt, company_id
    from {{ ref('int_roles_enriched') }}
    where se_rung >= 5
    union all
    select person_id, 'Head of GTM', role_id, career_step, start_dt, company_id
    from {{ ref('int_roles_enriched') }}
    where goal_family = 'Head of GTM'
),

first_goal as (   -- earliest goal role per person and goal
    select * from (
        select g.*, row_number() over (
            partition by person_id, goal
            order by career_step is null, career_step, start_dt) as rn
        from goal_roles g
    ) where rn = 1
),

first_dated as (
    select person_id, min(start_dt) as first_dated_role
    from {{ ref('int_roles_enriched') }}
    group by person_id
)

select
    f.person_id,
    f.goal,
    f.role_id                       as goal_role_id,
    f.start_dt                      as goal_start,
    f.company_id                    as goal_company_id,
    d.first_dated_role,
    prev.raw_title                  as feeder_title,
    prev.job_function               as feeder_function,
    prev.seniority_level            as feeder_seniority_level,
    prev.se_rung                    as feeder_se_rung,
    prev.company_id = f.company_id  as feeder_at_same_company,
    prev.tenure_months              as feeder_tenure_months
from first_goal f
left join {{ ref('int_roles_enriched') }} prev
    on prev.person_id = f.person_id and prev.career_step = f.career_step - 1
left join first_dated d
    on d.person_id = f.person_id