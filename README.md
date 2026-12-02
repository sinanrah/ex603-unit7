# EX603 Unit 7 - Query Performance Sprint

Name: Sinan Rahman
Teammates: none, I did this one on my own as a non-attendee

Database: ex603_data in PostgreSQL, loaded with the Unit 4 music streaming DDL and data files, then load_data_unit7_scaleup.sql (plays has 3,000,226 rows). I ran everything in DataGrip, and all plans are from my own database.

What's in the repo

report_a/ - Your Top Songs This Year: before plan, fix, after plan
report_b/ - Top Listeners This Month: before plan, fix, after plan (two after plans, one for each step of the fix)
report_c_bonus/ - Your Recent Listening: before plan, fix, after plan
indexes.sql - every index I'm keeping, with a reason for each
schema_recommendation.md - my choice for adding region

Notes

Report A's after plan was taken with idx_plays_user_played on (user_id, played_at). For Report C I dropped it and rebuilt it with the same name and key columns plus INCLUDE (track_id), so Report A still uses it and there is only one index for both reports.

For Report B I also dropped the starting idx_plays_played_at and rebuilt it with the same name plus INCLUDE (user_id, play_duration_seconds), so there is still only one index on played_at.
