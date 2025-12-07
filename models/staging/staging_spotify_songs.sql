{{ config(
    schema='staging',
    materialized='view'
) }}

with source as (

    select *
    from {{ source('raw', 'spotify_songs') }}

),

cleaned as (

    select
        track_id,
        md5(lower(trim(track_artist))) as artist_id,
        lower(trim(track_name)) as track_name,
        lower(trim(track_artist)) as track_artist,

        -- safe integer for popularity (0..100)
        {{ safe_int('track_popularity', 0, 100) }} as track_popularity,

        trim(track_album_id) as track_album_id,
        lower(trim(track_album_name)) as track_album_name,

        -- safe_date macro handles invalid strings like '######' -> NULL
        {{ safe_date('track_album_release_date') }} as track_album_release_date,

        trim(playlist_name) as playlist_name,
        trim(playlist_id) as playlist_id,

        -- Genre & Subgenre using macro clean_enum (uses variables from dbt_project.yml)
        {{ clean_enum('playlist_genre', 'playlist_genres') }} as playlist_genre,
        {{ clean_enum('playlist_subgenre', 'playlist_subgenres') }} as playlist_subgenre,

        -- audio features as safe numerics with expected ranges when appropriate
        {{ safe_numeric('danceability', 0, 1) }} as danceability,
        {{ safe_numeric('energy', 0, 1) }} as energy,
        {{ safe_numeric('speechiness', 0, 1) }} as speechiness,
        {{ safe_numeric('acousticness', 0, 1) }} as acousticness,
        {{ safe_numeric('instrumentalness', 0, 1) }} as instrumentalness,
        {{ safe_numeric('liveness', 0, 1) }} as liveness,
        {{ safe_numeric('valence', 0, 1) }} as valence,
        {{ safe_numeric('tempo', 0, 250) }} as tempo,
        {{ safe_int('duration_ms', 0) }} as duration_ms,

        -- loudness can be negative; enforce a reasonable range (-100 .. 20)
        {{ safe_numeric('loudness', -100, 20) }} as loudness,

        -- key & mode small ints, keys 0-11, mode 0/1
        {{ safe_int('key', 0, 11) }} as key,
        {{ safe_int('mode', 0, 1) }} as mode,

        -- track_id and playlist_id that are duplicate to remove it
        row_number() over (partition by track_id, playlist_id order by track_id, playlist_id) as rn
    from source

)

select distinct *
from cleaned
where
    rn = 1 
    and track_id is not null
    and track_name is not null
    and track_artist is not null
    and track_popularity is not null
    and track_album_id is not null
    and track_album_name is not null
    and track_album_release_date is not null
    and playlist_name is not null
    and playlist_id is not null
    and playlist_genre is not null
    and playlist_subgenre is not null
    and danceability is not null
    and energy is not null
    and key is not null
    and loudness is not null
    and mode is not null
    and speechiness is not null
    and acousticness is not null
    and instrumentalness is not null
    and liveness is not null
    and valence is not null
    and tempo is not null
    and duration_ms is not null
