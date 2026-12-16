with ranked as (
    select
        *,
        row_number() over (
            partition by person_id
            order by is_current desc, is_at_source_company desc,
                     seniority_level desc, start_dt desc
        ) as rn
    from {{ ref('int_roles_enriched') }}
),

current_role as (
    select * from ranked where rn = 1
)

select
    c.person_id,
    c.role_id                    as current_role_id,
    c.raw_title                  as current_title,
    c.goal_family                as current_goal_family,
    c.company_id                 as current_company_id,
    c.start_dt                   as current_role_start,
    f.role_id                    as feeder_role_id,
    f.raw_title                  as feeder_title,
    f.job_function               as feeder_function,
    f.seniority_level            as feeder_seniority_level,
    f.se_rung                    as feeder_se_rung,
    f.company_id = c.company_id  as feeder_at_same_company,   -- true = promoted internally
    f.tenure_months              as feeder_tenure_months
from current_role c
left join {{ ref('int_roles_enriched') }} f
    on  f.person_id   = c.person_id
    and f.career_step = c.career_step - 1