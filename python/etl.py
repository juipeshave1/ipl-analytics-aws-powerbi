"""IPL ETL: clean raw Cricsheet-derived CSVs and build a star schema.

Usage:  python python/etl.py            (reads data/raw, writes data/clean + data/ipl.db)
The same transformations run inside the AWS Lambda (see aws/lambda_handler.py).
"""
import sqlite3
from pathlib import Path
import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
RAW, CLEAN = ROOT / "data" / "raw", ROOT / "data" / "clean"

# Franchises renamed over the years -> one canonical team name
TEAM_MAP = {
    "Delhi Daredevils": "Delhi Capitals",
    "Kings XI Punjab": "Punjab Kings",
    "Rising Pune Supergiants": "Rising Pune Supergiant",
    "Royal Challengers Bengaluru": "Royal Challengers Bangalore",
}

def clean_deliveries(df: pd.DataFrame) -> pd.DataFrame:
    df.columns = df.columns.str.strip()                       # headers are space padded
    for c in df.select_dtypes(include=["object", "string"]):
        df[c] = df[c].str.strip()
    df = df.replace({"NA": None, "": None})
    df = df.rename(columns={"over": "over_no", "ball": "ball_no"})
    for c in ["match_id", "inning", "over_no", "ball_no", "batsman_runs", "extra_runs", "total_runs", "is_wicket"]:
        df[c] = pd.to_numeric(df[c]).astype("int32")
    for c in ["batting_team", "bowling_team"]:
        df[c] = df[c].replace(TEAM_MAP)
    df["is_legal_ball"] = (~df["extras_type"].isin(["wides", "noballs"])).astype("int8")
    df["phase"] = pd.cut(df["over_no"], [-1, 5, 14, 19], labels=["Powerplay", "Middle", "Death"]).astype(str)
    return df

def clean_matches(df: pd.DataFrame) -> pd.DataFrame:
    df = df.replace({"NA": None})
    for c in ["team1", "team2", "toss_winner", "winner"]:
        df[c] = df[c].replace(TEAM_MAP)
    df["season"] = df["season"].astype(str).str.slice(0, 4)   # '2007/08' -> '2007'; keeps one value per year
    df["date"] = pd.to_datetime(df["date"])
    return df

def build_star(matches: pd.DataFrame, deliveries: pd.DataFrame) -> dict:
    players = pd.Series(pd.concat([deliveries.batter, deliveries.bowler, deliveries.non_striker]).dropna().unique(), name="player_name")
    dim_player = players.sort_values().reset_index(drop=True).to_frame()
    dim_player.insert(0, "player_key", dim_player.index + 1)
    teams = pd.concat([matches.team1, matches.team2]).dropna().unique()
    dim_team = pd.DataFrame({"team_name": sorted(teams)}); dim_team.insert(0, "team_key", dim_team.index + 1)
    dim_venue = matches[["venue", "city"]].drop_duplicates("venue").sort_values("venue").reset_index(drop=True)
    dim_venue.insert(0, "venue_key", dim_venue.index + 1)
    dim_date = pd.DataFrame({"date": pd.date_range(matches.date.min(), matches.date.max())})
    dim_date["date_key"] = dim_date.date.dt.strftime("%Y%m%d").astype(int)
    dim_date["year"], dim_date["month"], dim_date["month_name"] = dim_date.date.dt.year, dim_date.date.dt.month, dim_date.date.dt.strftime("%b")
    dim_date["date"] = dim_date["date"].dt.strftime("%Y-%m-%d")

    pk, tk, vk = (dict(zip(d.iloc[:, 1], d.iloc[:, 0])) for d in (dim_player, dim_team, dim_venue))
    fact_match = pd.DataFrame({
        "match_id": matches.id, "date_key": matches.date.dt.strftime("%Y%m%d").astype(int), "season": matches.season,
        "match_type": matches.match_type, "venue_key": matches.venue.map(vk),
        "team1_key": matches.team1.map(tk), "team2_key": matches.team2.map(tk),
        "toss_winner_key": matches.toss_winner.map(tk), "toss_decision": matches.toss_decision,
        "winner_key": matches.winner.map(tk), "result": matches.result, "result_margin": pd.to_numeric(matches.result_margin, errors="coerce"),
        "player_of_match_key": matches.player_of_match.map(pk), "super_over": matches.super_over})
    fact_delivery = pd.DataFrame({
        "match_id": deliveries.match_id, "inning": deliveries.inning, "over_no": deliveries.over_no, "ball_no": deliveries.ball_no,
        "phase": deliveries.phase, "batting_team_key": deliveries.batting_team.map(tk), "bowling_team_key": deliveries.bowling_team.map(tk),
        "batter_key": deliveries.batter.map(pk), "bowler_key": deliveries.bowler.map(pk), "non_striker_key": deliveries.non_striker.map(pk),
        "batsman_runs": deliveries.batsman_runs, "extra_runs": deliveries.extra_runs, "total_runs": deliveries.total_runs,
        "extras_type": deliveries.extras_type, "is_legal_ball": deliveries.is_legal_ball, "is_wicket": deliveries.is_wicket,
        "dismissal_kind": deliveries.dismissal_kind, "player_dismissed_key": deliveries.player_dismissed.map(pk)})
    return dict(dim_player=dim_player, dim_team=dim_team, dim_venue=dim_venue, dim_date=dim_date, fact_match=fact_match, fact_delivery=fact_delivery)

def quality_checks(m, d, tables):
    assert m.id.is_unique, "duplicate match ids"
    assert set(d.match_id) <= set(m.id), "deliveries reference unknown matches"
    assert tables["fact_delivery"][["batter_key", "bowler_key", "batting_team_key"]].notna().all().all(), "orphan keys in fact_delivery"
    print(f"checks passed: {len(m)} matches, {len(d)} deliveries, {len(tables['dim_player'])} players")

if __name__ == "__main__":
    CLEAN.mkdir(parents=True, exist_ok=True)
    m = clean_matches(pd.read_csv(RAW / "matches_2008-2024.csv"))
    d = clean_deliveries(pd.read_csv(RAW / "deliveries_2008-2024.csv"))
    tables = build_star(m, d)
    quality_checks(m, d, tables)
    con = sqlite3.connect(ROOT / "data" / "ipl.db")
    for name, t in tables.items():
        t.to_csv(CLEAN / f"{name}.csv", index=False)
        t.to_sql(name, con, if_exists="replace", index=False)
    con.close()
    print("wrote", ", ".join(tables))
