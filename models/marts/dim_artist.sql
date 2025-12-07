{{ config(
    schema='marts',
    materialized='table'
) }}

-- Combine artists from both staging tables
with spotify_artists as (
    select
        distinct artist_id,
        track_artist as artist_name
    from {{ ref('staging_spotify_songs') }}
    where artist_id is not null
),

charts_artists as (
    select
        distinct artist_id,
        artist as artist_name
    from {{ ref('staging_charts') }}
    where artist_id is not null
),

combined as (
    select artist_id, artist_name from spotify_artists
    union
    select artist_id, artist_name from charts_artists
)

select
    artist_id,
    artist_name
from combined
where artist_id is not null
    and artist_name is not null
