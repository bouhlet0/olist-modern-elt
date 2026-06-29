select
    order_id,
    count(*) as review_count,
    avg(review_score)::numeric(3, 2) as avg_review_score,
    min(review_score) as min_review_score,
    max(review_score) as max_review_score,
    max(review_creation_date) as latest_review_creation_date
from {{ ref('stg_order_reviews') }}
group by order_id
