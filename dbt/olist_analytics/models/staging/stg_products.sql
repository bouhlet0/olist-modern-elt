select
    p.product_id,
    p.product_category_name,
    t.product_category_name_english,
    p.product_name_lenght::integer as product_name_length,
    p.product_description_lenght::integer as product_description_length,
    p.product_photos_qty::integer as product_photos_qty,
    p.product_weight_g::numeric(12, 2) as product_weight_g,
    p.product_length_cm::numeric(12, 2) as product_length_cm,
    p.product_height_cm::numeric(12, 2) as product_height_cm,
    p.product_width_cm::numeric(12, 2) as product_width_cm,
    p._ingested_at
from {{ source('raw', 'raw_products') }} p
left join {{ source('raw', 'raw_product_category_translation') }} t
    on p.product_category_name = t.product_category_name
