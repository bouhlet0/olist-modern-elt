select
    oi.order_id,
    oi.order_item_id,
    oi.product_id,
    oi.seller_id,
    o.customer_id,

    o.order_status,
    cast(o.order_purchase_timestamp as date) as order_date,
    o.order_purchase_timestamp,
    o.order_approved_at,
    o.order_delivered_carrier_date,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,

    oi.shipping_limit_date,
    oi.price,
    oi.freight_value,
    oi.price + oi.freight_value as gross_item_value,

    case
        when o.order_delivered_customer_date is null then null
        when o.order_estimated_delivery_date is null then null
        when o.order_delivered_customer_date > o.order_estimated_delivery_date then true
        else false
    end as is_late_delivery,

    case
        when o.order_delivered_customer_date is null then null
        when o.order_purchase_timestamp is null then null
        else extract(day from o.order_delivered_customer_date - o.order_purchase_timestamp)
    end as delivery_time_days

from {{ ref('stg_order_items') }} oi
left join {{ ref('stg_orders') }} o
    on oi.order_id = o.order_id
