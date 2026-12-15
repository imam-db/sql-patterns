-- Title: Top 5 Artists
-- Source: DataLemur
-- Link: https://datalemur.com/questions/top-fans-rank
-- Difficulty: Medium
-- Dialect: PostgreSQL
-- Patterns: aggregation, ranking
-- Note: Join songs to artists, count top-10 chart songs per artist, then DENSE_RANK artists by that count and keep the top five.

WITH artist_song AS
(
  SELECT a.artist_name,
    s.song_id,
    gsr.rank
  FROM global_song_rank AS gsr
  INNER JOIN songs AS s
    ON gsr.song_id = s.song_id
  INNER JOIN artists AS a
    ON a.artist_id = s.artist_id
  WHERE rank < 11
),
artist_totalsong AS
(
  SELECT artist_name,
    COUNT(song_id) AS total_song
  FROM artist_song
  GROUP BY artist_name
  ORDER BY total_song DESC
),
final AS
(
  SELECT artist_name,
    DENSE_RANK() OVER(ORDER BY total_song DESC) AS artist_rank
  FROM artist_totalsong
)
SELECT *
FROM final
WHERE artist_rank <=5;
