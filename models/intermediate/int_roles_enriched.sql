with roles as (
    select
        r.*,
        t.std_title,
        t.job_function,
        t.seniority_level,
        t.goal_family,                              -- 'Head of SE' / 'Head of GTM' / null
        r.parse_confidence in ('high', 'medium')    as is_trusted
    from {{ ref('stg_roles') }} r
    left join {{ ref('stg_title_mapping') }} t
        on t.raw_title = r.raw_title
),

stepped as (   -- number each person's dated, trustworthy jobs in order
    select
        role_id,
        row_number() over (partition by person_id order by start_dt, role_id) as career_step
    from roles
    where start_dt is not null
      and (is_trusted or is_current)
)

select
    roles.*,
    case
        when start_dt is not null and (end_dt is not null or is_current)
            then date_diff(coalesce(end_dt, current_date()), start_dt, month)
    end as tenure_months,
    stepped.career_step
from roles
left join stepped
    on stepped.role_id = roles.role_id