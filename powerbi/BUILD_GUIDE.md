# Power BI build guide: IPL Analytics Dashboard

## 1. Load (Power Query)
Get Data -> Text/CSV -> import the six files in `data/clean/`. Set `date_key`, keys and runs to Whole Number. Turn off auto date/time (Options -> Current file -> Data load).

## 2. Model (star schema)
Relationships, all one-to-many, single direction, from dimension to fact:
- `dim_player[player_key]` -> `fact_delivery[batter_key]` (active) and `[bowler_key]` (inactive, use USERELATIONSHIP)
- `dim_team[team_key]` -> `fact_delivery[batting_team_key]` (active), `[bowling_team_key]` (inactive)
- `dim_team[team_key]` -> `fact_match[winner_key]` (active); `[toss_winner_key]` (inactive)
- `dim_venue[venue_key]` -> `fact_match[venue_key]`; `dim_date[date_key]` -> `fact_match[date_key]`; `fact_match[match_id]` -> `fact_delivery[match_id]` (one-to-many)
Hide all key columns. Mark `dim_date` as the date table.

## 3. DAX measures (create a `_Measures` table)
```
Runs = SUM(fact_delivery[batsman_runs])
Balls Faced = CALCULATE(COUNTROWS(fact_delivery), fact_delivery[extras_type] <> "wides")
Strike Rate = DIVIDE([Runs], [Balls Faced]) * 100
Wickets = CALCULATE(SUM(fact_delivery[is_wicket]), NOT(fact_delivery[dismissal_kind] IN {"run out","retired hurt","retired out","obstructing the field"}))
Legal Balls = SUM(fact_delivery[is_legal_ball])
Economy = DIVIDE(SUM(fact_delivery[total_runs]), [Legal Balls]) * 6
Matches = DISTINCTCOUNT(fact_match[match_id])
Wins = CALCULATE([Matches], USERELATIONSHIP(dim_team[team_key], fact_match[winner_key]))
Win % = DIVIDE([Wins], [Matches])
Toss Win Match % = 
  VAR TossWins = CALCULATE([Matches], USERELATIONSHIP(dim_team[team_key], fact_match[toss_winner_key]), fact_match[winner_key] = fact_match[toss_winner_key])
  RETURN DIVIDE(TossWins, CALCULATE([Matches], NOT(ISBLANK(fact_match[winner_key]))))
Runs LY = CALCULATE([Runs], SAMEPERIODLASTYEAR(dim_date[date]))
Runs YoY % = DIVIDE([Runs] - [Runs LY], [Runs LY])
```
Note: `Wins` and per-team measures need the team on rows from `dim_team`. For a team's matches use a bridge or a calculated team-per-match table if you want team1/team2 combined (SQL case study 4 shows the logic).

## 4. Layout (3 pages, 1280x720)
- **Overview:** KPI cards (Matches, Runs, Strike Rate), runs by season (line), wins by team (bar), toss decision share (donut). Season slicer left.
- **Players:** top batters table with data bars, strike-rate by phase (clustered column using `phase`), bowler economy scatter.
- **Venues & toss:** map or bar of chase-win % by venue, toss-win vs match-win trend.
Design rules: one accent colour per page, max 6 visuals, titles that say the insight ("Chasing wins more at Eden Gardens"), consistent fonts, no 3D, aligned grid.

## 5. Performance tuning (this gives you a real number)
1. Open **View -> Performance analyzer -> Start recording -> Refresh visuals**. Note total ms per page.
2. Apply: star schema (you already have it), remove unused columns, set keys to integers, use measures not calculated columns, turn off auto date/time, cut visuals per page.
3. Record again. Write down **before and after**, e.g. "Overview page load: X s to Y s". That is your honest metric for the portfolio and interviews.

## 6. Publish
Home -> Publish -> choose workspace -> Power BI Service -> File -> Embed report -> **Publish to web (public)**. Copy the link and use it as the "View live dashboard" button on your site. Only do this because the data is public.
