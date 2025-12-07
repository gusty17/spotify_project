{{ config(
    schema='marts',
    materialized='table'
) }}

with songs_data as (
    select
        track_id,
        artist_id,
        playlist_id,
        track_name,
        track_album_id,
        track_popularity,
        danceability,
        energy,
        speechiness,
        acousticness,
        instrumentalness,
        liveness,
        loudness,
        tempo,
        duration_ms,
        valence
    from {{ ref('staging_spotify_songs') }}
),
playlist_count as (
    select
        track_id,
        count(distinct playlist_id) as playlist_count
    from songs_data
    group by track_id
)

select
    s.track_id,
    s.playlist_id,
    s.artist_id,  
    s.track_album_id as album_id,       
    s.track_popularity,
    s.danceability,
    s.energy,
    s.speechiness,
    s.acousticness,
    s.instrumentalness,
    s.liveness,
    s.loudness,
    s.tempo,
    s.duration_ms,
    s.valence,
    coalesce(p.playlist_count, 0) as playlist_count
from songs_data s
left join playlist_count p on s.track_id = p.track_id