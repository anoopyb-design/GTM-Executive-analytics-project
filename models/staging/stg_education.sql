select
    person_id,
    degree_level,
    field_of_study,
    school,
    is_technical
from {{ source('raw', 'se_and_gtm_data') }}
where _file = 'education.csv'