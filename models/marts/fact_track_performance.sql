{{ config(
    schema='marts',
    materialized='table'
) }}

with chart_top200_count as (
    select
        track_id,
        count(*) as top200_appearances,
        count(distinct date) as top200_distinct_dates,
        avg(rank) as avg_rank_top200,
        min(rank) as best_rank_top200,
        sum(streams) as total_streams_top200
    from {{ ref('staging_charts') }}
    where chart = 'top200'
    group by track_id
),

playlist_count as (
    select
        track_id,
        count(distinct playlist_id) as playlist_count
    from {{ ref('staging_spotify_songs') }}
    group by track_id
)

select
    coalesce(c.track_id, p.track_id) as track_id,
    coalesce(c.top200_appearances, 0) as top200_appearances,
    coalesce(c.top200_distinct_dates, 0) as top200_distinct_dates,
    c.avg_rank_top200,
    c.best_rank_top200,
    coalesce(c.total_streams_top200, 0) as total_streams_top200,
    coalesce(p.playlist_count, 0) as playlist_count
from chart_top200_count c
full outer join playlist_count p
    on c.track_id = p.track_id
order by top200_appearances desc, playlist_count desc
