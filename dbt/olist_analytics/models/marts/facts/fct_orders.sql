select
    o.order_id,
    o.customer_id,
    o.order_status,

    o.order_purchase_timestamp::date as order_date,
    o.order_purchase_timestamp,
    o.order_approved_at,
    o.order_delivered_carrier_date,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,

    p.payment_count,
    p.total_payment_value,
    p.max_payment_installments,
    p.payment_types,

    r.review_count,
    r.avg_review_score,
    r.min_review_score,
    r.max_review_score,
    r.latest_review_creation_date,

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

from {{ ref('stg_orders') }} o
left join {{ ref('int_order_payments') }} p
    on o.order_id = p.order_id
left join {{ ref('int_order_reviews') }} r
    on o.order_id = r.order_id
