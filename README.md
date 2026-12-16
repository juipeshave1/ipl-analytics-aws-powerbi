# IPL Analytics: from raw cricket data to a Power BI dashboard
![Overview](docs/overview.png)

An end-to-end data project on 17 seasons of the Indian Premier League (2008-2024): **1,095 matches and 260,920 ball-by-ball deliveries**, cleaned with Python, modelled as a star schema, queried with SQL, orchestrated on AWS, and presented in Power BI.

| Layer | What it does | Where |
|---|---|---|
| Python ETL | Cleans padded headers/values, standardises renamed teams, adds `phase` and `is_legal_ball`, builds dimension and fact tables, runs data-quality checks | `python/etl.py` |
| Star schema | `fact_delivery`, `fact_match`, `dim_player`, `dim_team`, `dim_venue`, `dim_date` | `data/clean/` |
| SQL | 6 case studies using CTEs, window functions (`LAG`, `RANK`, rolling averages) | `sql/case_studies.sql` |
| AWS | S3 -> EventBridge -> Step Functions -> Lambda -> Parquet -> Athena | `aws/` |
| Power BI | Model, DAX measures, 3-page dashboard, performance tuning | `powerbi/BUILD_GUIDE.md` |

## Run it
```bash
bash data/download.sh      # fetch the public CSVs
pip install -r requirements.txt
python python/etl.py       # writes data/clean/*.csv and data/ipl.db
```

## What the data says (all computed with the SQL in this repo)
- Mumbai Indians lead all-time wins with 144, ahead of Chennai Super Kings (138) and Kolkata Knight Riders (131).
- Winning the toss is close to a coin flip: the toss winner won **50.8%** of 1,090 decided matches, and that share has fallen to 43.7% in 2024.
- Scoring is fastest at the end: **9.96 runs per over in the death overs** vs about 7.8 in the powerplay and middle overs.
- Highest death-over strike rate (min. 500 balls): AB de Villiers at 222.9.
- Best powerplay economy (min. 600 legal balls): SL Malinga at 6.30.
- Chasing is strongest at Sawai Mansingh Stadium, where the chasing side won 68.1% of 47 decided matches.

## Engineering notes
- The raw deliveries file has space-padded headers and values; the ETL normalises them before typing columns.
- Franchise renames (e.g. Delhi Daredevils to Delhi Capitals) are mapped so team history is continuous.
- Quality checks assert unique match IDs and that every fact row resolves to a dimension key.

Data: public IPL ball-by-ball data derived from Cricsheet, via the Kaggle "IPL Complete Dataset (2008-2024)".
