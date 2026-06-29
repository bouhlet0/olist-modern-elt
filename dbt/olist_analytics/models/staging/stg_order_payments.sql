select
    order_id,
    payment_sequential,
    payment_type,
    payment_installments,
    cast(payment_value as numeric(12, 2)) as payment_value,
    _ingested_at
from {{ source('raw', 'raw_order_payments') }}
