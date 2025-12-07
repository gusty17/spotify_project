{{ config(
    schema='marts',
    materialized='table'
) }}

with chart_data as (
    select
        track_id,
        artist_id,
        date,
        region,
        chart,
        rank,
        trend,
        streams
    from {{ ref('staging_charts') }}
    where streams is not null
),

top200_count as (
    select
        track_id,
        count(*) as top200_appearances,
        count(distinct date) as top200_distinct_dates,
        min(rank) as best_rank_top200,
        avg(rank) as avg_rank_top200
    from chart_data
    where chart = 'top200'
    group by track_id
)

select
    c.track_id,
    c.artist_id,
    c.date,
    c.region,
    c.chart,
    c.rank,
    c.trend,
    c.streams,
    coalesce(t.top200_appearances, 0) as top200_appearances,
    coalesce(t.top200_distinct_dates, 0) as top200_distinct_dates,
    t.best_rank_top200,
    t.avg_rank_top200
from chart_data c
left join top200_count t on c.track_id = t.track_id
