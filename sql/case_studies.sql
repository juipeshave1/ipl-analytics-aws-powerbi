-- Q1. Does winning the toss win the match? (by season, with a running 3-season average)
WITH decided AS (
  SELECT season, CASE WHEN toss_winner_key = winner_key THEN 1 ELSE 0 END AS toss_winner_won
  FROM fact_match WHERE winner_key IS NOT NULL
), by_season AS (
  SELECT season, COUNT(*) AS matches, ROUND(100.0*SUM(toss_winner_won)/COUNT(*),1) AS toss_win_pct FROM decided GROUP BY season
)
SELECT season, matches, toss_win_pct,
       ROUND(AVG(toss_win_pct) OVER (ORDER BY season ROWS BETWEEN 2 PRECEDING AND CURRENT ROW),1) AS rolling_3yr_pct
FROM by_season ORDER BY season;

-- Q2. Most explosive death-over hitters (overs 16-20), minimum 500 balls faced
SELECT p.player_name, SUM(f.batsman_runs) AS runs, SUM(CASE WHEN f.extras_type IS NOT 'wides' THEN 1 ELSE 0 END) AS balls,
       ROUND(100.0*SUM(f.batsman_runs)/SUM(CASE WHEN f.extras_type IS NOT 'wides' THEN 1 ELSE 0 END),1) AS strike_rate
FROM fact_delivery f JOIN dim_player p ON p.player_key = f.batter_key
WHERE f.phase = 'Death'
GROUP BY p.player_name HAVING balls >= 500
ORDER BY strike_rate DESC LIMIT 5;

-- Q3. Best powerplay economy (min 600 legal balls)
SELECT p.player_name, ROUND(6.0*SUM(f.total_runs - CASE WHEN f.extras_type IN ('byes','legbyes') THEN f.total_runs ELSE 0 END)/SUM(f.is_legal_ball),2) AS economy,
       SUM(f.is_legal_ball) AS legal_balls
FROM fact_delivery f JOIN dim_player p ON p.player_key = f.bowler_key
WHERE f.phase = 'Powerplay'
GROUP BY p.player_name HAVING legal_balls >= 600
ORDER BY economy LIMIT 5;

-- Q4. Season-on-season win % per team using LAG (change vs previous season)
WITH games AS (
  SELECT season, team1_key AS team_key, winner_key FROM fact_match WHERE winner_key IS NOT NULL
  UNION ALL
  SELECT season, team2_key, winner_key FROM fact_match WHERE winner_key IS NOT NULL
), pct AS (
  SELECT g.season, t.team_name, COUNT(*) AS played, ROUND(100.0*SUM(g.team_key = g.winner_key)/COUNT(*),1) AS win_pct
  FROM games g JOIN dim_team t USING (team_key) GROUP BY g.season, t.team_name HAVING played >= 10
)
SELECT season, team_name, win_pct,
       ROUND(win_pct - LAG(win_pct) OVER (PARTITION BY team_name ORDER BY season),1) AS change_vs_prev_season
FROM pct ORDER BY ABS(COALESCE(win_pct - LAG(win_pct) OVER (PARTITION BY team_name ORDER BY season),0)) DESC LIMIT 5;

-- Q5. Chasing vs defending: who wins more at each venue (venues with 30+ decided matches)?
WITH inn AS (
  SELECT match_id, MAX(CASE WHEN inning=1 THEN batting_team_key END) AS bat_first_team FROM fact_delivery WHERE inning IN (1,2) GROUP BY match_id
)
SELECT v.venue, COUNT(*) AS matches,
       ROUND(100.0*SUM(CASE WHEN m.winner_key <> i.bat_first_team THEN 1 ELSE 0 END)/COUNT(*),1) AS chase_win_pct
FROM fact_match m JOIN inn i USING (match_id) JOIN dim_venue v USING (venue_key)
WHERE m.winner_key IS NOT NULL GROUP BY v.venue HAVING matches >= 30 ORDER BY chase_win_pct DESC LIMIT 5;

-- Q6. Dominant players: top player of the match award winners, with rank and share of all awards (RANK + window total)
SELECT p.player_name, COUNT(*) AS awards,
       RANK() OVER (ORDER BY COUNT(*) DESC) AS rnk,
       ROUND(100.0*COUNT(*)/SUM(COUNT(*)) OVER (),2) AS pct_of_all_awards
FROM fact_match m JOIN dim_player p ON p.player_key = m.player_of_match_key
GROUP BY p.player_name ORDER BY awards DESC LIMIT 5;
