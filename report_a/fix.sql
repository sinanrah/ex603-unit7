-- Report A fix: Your Top Songs This Year
-- Before: Postgres read through plays and threw away almost every row because
-- nothing let it go straight to one user's plays.
-- Fix: composite index with user_id first (equality filter) and played_at second (range filter).
CREATE INDEX IF NOT EXISTS idx_plays_user_played ON plays (user_id, played_at);
ANALYZE plays;

-- Query is the same as before, only the index changed
EXPLAIN (ANALYZE, BUFFERS)
SELECT s.song_id, s.title, COUNT(*) AS play_count
FROM   plays p
JOIN   songs s ON s.song_id = p.track_id
WHERE  p.user_id = 1
  AND  p.played_at >= '2025-01-01'
  AND  p.played_at <  '2026-01-01'
GROUP  BY s.song_id, s.title
ORDER  BY play_count DESC, s.song_id ASC
LIMIT  20;
