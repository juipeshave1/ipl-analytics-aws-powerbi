CREATE DATABASE IF NOT EXISTS ipl;

CREATE EXTERNAL TABLE IF NOT EXISTS ipl.fact_delivery (
  match_id int, inning int, over_no int, ball_no int, phase string,
  batting_team_key int, bowling_team_key int, batter_key int, bowler_key int, non_striker_key int,
  batsman_runs int, extra_runs int, total_runs int, extras_type string, is_legal_ball int,
  is_wicket int, dismissal_kind string, player_dismissed_key int)
STORED AS PARQUET LOCATION 's3://YOUR-BUCKET/curated/fact_delivery/';

CREATE EXTERNAL TABLE IF NOT EXISTS ipl.fact_match (
  match_id int, date_key int, season string, match_type string, venue_key int, team1_key int, team2_key int,
  toss_winner_key int, toss_decision string, winner_key int, result string, result_margin double,
  player_of_match_key int, super_over string)
STORED AS PARQUET LOCATION 's3://YOUR-BUCKET/curated/fact_match/';

CREATE EXTERNAL TABLE IF NOT EXISTS ipl.dim_player (player_key int, player_name string) STORED AS PARQUET LOCATION 's3://YOUR-BUCKET/curated/dim_player/';
CREATE EXTERNAL TABLE IF NOT EXISTS ipl.dim_team   (team_key int, team_name string)     STORED AS PARQUET LOCATION 's3://YOUR-BUCKET/curated/dim_team/';
CREATE EXTERNAL TABLE IF NOT EXISTS ipl.dim_venue  (venue_key int, venue string, city string) STORED AS PARQUET LOCATION 's3://YOUR-BUCKET/curated/dim_venue/';
