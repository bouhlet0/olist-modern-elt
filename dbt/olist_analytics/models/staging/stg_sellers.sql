select
    seller_id,
    seller_zip_code_prefix,
    seller_city,
    seller_state,
    _ingested_at
from {{ source('raw', 'raw_sellers') }}
