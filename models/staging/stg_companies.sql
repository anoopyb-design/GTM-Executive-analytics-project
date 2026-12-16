select
    company_id,
    company_name,
    ticker,
    is_sec_filer                              as is_public_company,
    sic_description                           as industry,
    coalesce(size_tier, 'Unknown / private')  as size_tier,
    hq_city,
    hq_state_or_country
from {{ source('raw', 'se_and_gtm_data') }}
where _file = 'companies.csv'