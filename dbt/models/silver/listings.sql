select
    id,
    host_id,
    name,
    neighbourhood_cleansed as neighbourhood,
    property_type,
    room_type,
    try_cast(latitude as double) as latitude,
    try_cast(longitude as double) as longitude,
    try_cast(accommodates as integer) as accommodates,
    try_cast(bedrooms as integer) as bedrooms,
    try_cast(replace(replace(price, '$', ''), ',', '') as decimal(10, 2)) as price,
    case host_is_superhost
        when 't' then true
        when 'f' then false
    end as is_superhost,
    try_cast(number_of_reviews as integer) as number_of_reviews,
    try_cast(review_scores_rating as double) as review_scores_rating,
    try_cast(last_scraped as date) as last_scraped,
    try_cast(snapshot_date as date) as snapshot_date
from {{ source('bronze', 'listings') }}