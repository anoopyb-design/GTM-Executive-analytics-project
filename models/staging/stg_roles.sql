select
    role_id,
    person_id,
    company_id,
    company_name_raw,
    raw_title,
    se_rung,
    case
        when length(start_date) = 7 then parse_date('%Y-%m', start_date)
        when length(start_date) = 4 then date(cast(start_date as int64), 1, 1)
    end as start_dt,
    case
        when length(end_date) = 7 then last_day(parse_date('%Y-%m', end_date), month)
        when length(end_date) = 4 then date(cast(end_date as int64), 12, 31)
    end as end_dt,
    date_precision,
    is_current,
    is_at_source_company,
    parse_confidence,
    source
from {{ source('raw', 'se_and_gtm_data') }}
where _file = 'roles.csv'