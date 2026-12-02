-- Report C fix: Your Recent Listening
-- The query only needs user_id, played_at and track_id from plays.
-- Report A's index already has user_id and played_at in the right order, so instead
-- of adding a second index I rebuilt it with track_id added through INCLUDE.
-- That lets Postgres answer from the index alone (Index Only Scan).
DROP INDEX IF EXISTS idx_plays_user_played;
CREATE INDEX idx_plays_user_played ON plays (user_id, played_at) INCLUDE (track_id);
-- VACUUM updates the visibility map so the index-only scan doesn't need heap fetches
VACUUM ANALYZE plays;

EXPLAIN (ANALYZE, BUFFERS)
SELECT p.played_at, s.title
FROM   plays p
JOIN   songs s ON s.song_id = p.track_id
WHERE  p.user_id = 1
ORDER  BY p.played_at DESC
LIMIT  50;
