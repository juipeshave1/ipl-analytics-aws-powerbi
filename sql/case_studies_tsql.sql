-- IPL case studies: SQL Server (T-SQL) version
-- Run in SSMS against the database 'ipl' (tables: fact_match, fact_delivery, dim_player, dim_team, dim_venue)


-- Q1. Does winning the toss win the match? By season, with a rolling 3-season average
WITH decided AS (
  SELECT season, CASE WHEN toss_winner_key = winner_key THEN 1 ELSE 0 END AS toss_winner_won
  FROM fact_match WHERE winner_key IS NOT NULL
), by_season AS (
  SELECT season, COUNT(*) AS matches,
         ROUND(100.0 * SUM(toss_winner_won) / COUNT(*), 1) AS toss_win_pct
  FROM decided GROUP BY season
)
SELECT season, matches, toss_win_pct,
       ROUND(AVG(toss_win_pct) OVER (ORDER BY season ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 1) AS rolling_3yr_pct
FROM by_season ORDER BY season;

-- Q2. Most explosive death-over hitters (overs 16-20), minimum 500 balls faced
SELECT TOP 5 p.player_name, SUM(f.batsman_runs) AS runs,
       SUM(CASE WHEN ISNULL(f.extras_type, '') <> 'wides' THEN 1 ELSE 0 END) AS balls,
       ROUND(100.0 * SUM(f.batsman_runs) / SUM(CASE WHEN ISNULL(f.extras_type, '') <> 'wides' THEN 1 ELSE 0 END), 1) AS strike_rate
FROM fact_delivery f JOIN dim_player p ON p.player_key = f.batter_key
WHERE f.phase = 'Death'
GROUP BY p.player_name
HAVING SUM(CASE WHEN ISNULL(f.extras_type, '') <> 'wides' THEN 1 ELSE 0 END) >= 500
ORDER BY strike_rate DESC;

-- Q3. Best powerplay economy (minimum 600 legal balls)
SELECT TOP 5 p.player_name,
       ROUND(6.0 * SUM(f.total_runs - CASE WHEN f.extras_type IN ('byes', 'legbyes') THEN f.total_runs ELSE 0 END) / SUM(f.is_legal_ball), 2) AS economy,
       SUM(f.is_legal_ball) AS legal_balls
FROM fact_delivery f JOIN dim_player p ON p.player_key = f.bowler_key
WHERE f.phase = 'Powerplay'
GROUP BY p.player_name
HAVING SUM(f.is_legal_ball) >= 600
ORDER BY economy;

-- Q4. Biggest season-on-season swings in win % per team (LAG)
WITH games AS (
  SELECT season, team1_key AS team_key, winner_key FROM fact_match WHERE winner_key IS NOT NULL
  UNION ALL
  SELECT season, team2_key, winner_key FROM fact_match WHERE winner_key IS NOT NULL
), pct AS (
  SELECT g.season, t.team_name, COUNT(*) AS played,
         ROUND(100.0 * SUM(CASE WHEN g.team_key = g.winner_key THEN 1 ELSE 0 END) / COUNT(*), 1) AS win_pct
  FROM games g JOIN dim_team t ON t.team_key = g.team_key
  GROUP BY g.season, t.team_name HAVING COUNT(*) >= 10
), chg AS (
  SELECT season, team_name, win_pct,
         ROUND(win_pct - LAG(win_pct) OVER (PARTITION BY team_name ORDER BY season), 1) AS change_vs_prev_season
  FROM pct
)
SELECT TOP 5 season, team_name, win_pct, change_vs_prev_season
FROM chg ORDER BY ABS(ISNULL(change_vs_prev_season, 0)) DESC;

-- Q5. Chasing vs defending: venues with 30+ decided matches, highest chase-win %
WITH inn AS (
  SELECT match_id, MAX(CASE WHEN inning = 1 THEN batting_team_key END) AS bat_first_team
  FROM fact_delivery WHERE inning IN (1, 2) GROUP BY match_id
)
SELECT TOP 5 v.venue, COUNT(*) AS matches,
       ROUND(100.0 * SUM(CASE WHEN m.winner_key <> i.bat_first_team THEN 1 ELSE 0 END) / COUNT(*), 1) AS chase_win_pct
FROM fact_match m
JOIN inn i ON i.match_id = m.match_id
JOIN dim_venue v ON v.venue_key = m.venue_key
WHERE m.winner_key IS NOT NULL
GROUP BY v.venue HAVING COUNT(*) >= 30
ORDER BY chase_win_pct DESC;

-- Q6. Player of the Match leaders, with RANK and share of all awards
SELECT TOP 5 p.player_name, COUNT(*) AS awards,
       RANK() OVER (ORDER BY COUNT(*) DESC) AS rnk,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_of_all_awards
FROM fact_match m JOIN dim_player p ON p.player_key = m.player_of_match_key
GROUP BY p.player_name
ORDER BY awards DESC;
