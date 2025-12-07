{{ config(
    schema='staging',
    materialized='view'
) }}

with source as (
    select
        title,
        rank,
        date::text as date_text,  -- cast column to text here
        artist,
        url,
        region,
        chart,
        trend,
        streams
    from {{ source('raw', 'charts') }}
),
normalized as (
    select
        lower(trim(title)) as title,
        lower(trim(region)) as region,
        lower(trim(artist)) as artist_raw,
        
        {{ safe_numeric('rank', 1, 200) }} as rank,
        {{ safe_date('date_text') }} as date,
        
        -- Extract track_id from URL (value after /track/)
        substring(url from '/track/([a-zA-Z0-9]+)') as track_id,
        
        url,
        --chart and trend using clean_enum macro
        {{ clean_enum('chart', 'chart_types') }} as chart,
        {{ clean_enum('trend', 'trend_types') }} as trend,

        -- streams: for viral50, nulls mean 0 streams
        case
            when chart = 'viral50' and streams is null then 0
            else streams
        end as streams
    from source

)

select
    track_id,
    title as track_name,
    md5(trim(artist_item)) as artist_id,
    trim(artist_item) as artist,
    rank,
    date,
    url,
    region,
    chart,
    trend,
    streams
from normalized
cross join lateral unnest(
    regexp_split_to_array(
        replace(artist_raw, '&', ','), 
        ','
    )
) as artist_item
where 
    title is not null
    and rank is not null
    and date is not null
    and region is not null
    and chart is not null
    and trend is not null
    and streams is not null 
    and artist_item <> ''
    and track_id is not null