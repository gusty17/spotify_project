{{ config(
    schema='marts',
    materialized='table'
) }}

select 
    distinct (track_album_id) as album_id,
    track_album_name as album_name,
    track_album_release_date as release_date
from {{ ref('staging_spotify_songs') }}

