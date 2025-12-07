{{ config(
    schema='marts',
    materialized='table'
) }}

-- Combine tracks from both staging tables
with spotify_tracks as (
    select
        distinct track_id,
        track_name,
        artist_id,
        track_album_id as album_id,
        track_album_release_date as release_date,
        key,
        loudness,
        mode,
        duration_ms,
        tempo,
        valence
    from {{ ref('staging_spotify_songs') }}
    where track_id is not null
),

charts_tracks as (
    select
        distinct track_id as track_id,
        track_name,
        artist_id,
        null::text as album_id,
        null::date as release_date,
        null::int as key,
        null::numeric as loudness,
        null::int as mode,
        null::int as duration_ms,
        null::numeric as tempo,
        null::numeric as valence
    from {{ ref('staging_charts') }}
    where track_id is not null
),

combined as (
    -- Get all Spotify tracks
    select * from spotify_tracks
    
    union all
    
    -- Get Charts tracks that DON'T exist in Spotify (avoid duplicates)
    select c.* from charts_tracks c
    where not exists (
        select 1 from spotify_tracks s 
        where s.track_id = c.track_id
    )
)

select
    track_id,
    track_name,
    artist_id,
    album_id,
    release_date,
    key,
    loudness,
    mode,
    duration_ms,
    tempo,
    valence
from combined
