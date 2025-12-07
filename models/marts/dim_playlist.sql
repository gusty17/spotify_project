{{ config(
    schema='marts',
    materialized='table'
) }}

with ranked_playlists as (
    select
        *,
        row_number() over (partition by playlist_id order by playlist_name) as p_rank
    from {{ ref('staging_spotify_songs') }}
)

select
    playlist_id,
    playlist_name,
    playlist_genre,
    playlist_subgenre
from ranked_playlists
where p_rank = 1
