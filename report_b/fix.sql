-- Report B fix: Top Listeners This Month

-- Step 1: make the WHERE SARGable.
-- DATE(p.played_at) wraps the indexed column in a function, so idx_plays_played_at
-- couldn't be used and the whole table was scanned.
-- Comparing played_at to a range lets the index be used.
-- < '2026-01-01' keeps every play on Dec 31, same as the old BETWEEN on DATE().
EXPLAIN (ANALYZE, BUFFERS)
SELECT a.account_id, a.name,
       ROUND(SUM(p.play_duration_seconds) / 60.0, 1) AS minutes
FROM   accounts a
JOIN   plays p ON p.user_id = a.account_id
WHERE  p.played_at >= '2025-12-01'
  AND  p.played_at <  '2026-01-01'
GROUP  BY a.account_id, a.name
ORDER  BY minutes DESC NULLS LAST, a.account_id ASC
LIMIT  20;

-- Step 2: after step 1 the index was used, but the Bitmap Heap Scan still read
-- almost every page of plays. December plays are spread all over the table, so
-- each matching row was on a different page and the time barely changed.
-- Rebuilding idx_plays_played_at with the two other columns the query needs from
-- plays (user_id, play_duration_seconds) lets it run as an Index Only Scan.
-- I replaced the old index instead of adding a second one on played_at.
DROP INDEX IF EXISTS idx_plays_played_at;
CREATE INDEX idx_plays_played_at ON plays (played_at) INCLUDE (user_id, play_duration_seconds);
-- VACUUM updates the visibility map so the index-only scan doesn't need heap fetches
VACUUM ANALYZE plays;

EXPLAIN (ANALYZE, BUFFERS)
SELECT a.account_id, a.name,
       ROUND(SUM(p.play_duration_seconds) / 60.0, 1) AS minutes
FROM   accounts a
JOIN   plays p ON p.user_id = a.account_id
WHERE  p.played_at >= '2025-12-01'
  AND  p.played_at <  '2026-01-01'
GROUP  BY a.account_id, a.name
ORDER  BY minutes DESC NULLS LAST, a.account_id ASC
LIMIT  20;
