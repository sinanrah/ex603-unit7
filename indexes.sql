-- Indexes I'm keeping on plays (primary key not listed).
-- They start with different columns, so neither one overlaps the other.

-- Report B: finds December's plays by played_at, and INCLUDE has the other two columns Report B needs so it can use an index-only scan.
CREATE INDEX IF NOT EXISTS idx_plays_played_at ON plays (played_at) INCLUDE (user_id, play_duration_seconds);

-- Reports A and C: finds one listener's plays by date, and INCLUDE (track_id) lets both use an index-only scan.
CREATE INDEX IF NOT EXISTS idx_plays_user_played ON plays (user_id, played_at) INCLUDE (track_id);
