# Learn this by heart

## 30-second intro
"I'm Jui, a data engineer and Power BI developer with four years of experience. I build AWS serverless pipelines with Step Functions, Lambda and Athena, model the data in star schemas, and deliver Power BI dashboards that teams across Asia Pacific rely on. I like the part where a messy question becomes something people can trust."

## Explain each project in four sentences (Problem, Build, Decision, Result)
**IPL pipeline.** I wanted an end-to-end project on public data. I built S3 -> Step Functions -> Lambda -> Parquet -> Athena, with validation and retries. A key decision was converting CSV to partition-friendly Parquet so Athena scans less data. It processes 260,920 deliveries and every run is checked for duplicate IDs and orphan keys.
**Power BI dashboard.** The raw data is two flat files, so I modelled it as a star schema with six tables. I wrote DAX for strike rate, economy, toss win % and year-on-year change, and used inactive relationships with USERELATIONSHIP for toss winner and bowler. I measured load times with Performance Analyzer before and after tuning [add your real numbers].
**SQL case studies.** Six questions answered with CTEs, `LAG`, `RANK` and rolling averages, for example how toss advantage has dropped from 58% in 2021 to 44% in 2024.

## Questions you WILL get
- *Star schema vs flat table?* Smaller model, faster filters, one definition of each dimension, easier DAX.
- *Why Step Functions over cron?* Retries, error branches, visible state, no servers.
- *How do you make a slow report fast?* Measure first (Performance Analyzer), then fix the model (star schema, remove unused columns, integer keys), then measures over calculated columns, then reduce visuals and use aggregations.
- *Calculated column vs measure?* Column is computed at refresh and stored per row; measure is computed at query time in filter context.
- *Window function example?* `LAG(win_pct) OVER (PARTITION BY team ORDER BY season)` for change vs last season.
- *Biggest challenge?* The raw file had space-padded headers and renamed teams. I normalised them in the ETL and added checks.
- *Tell me about stakeholders.* I supported users across Asia Pacific in different time zones, so I prioritised clear definitions of each KPI and dashboards that needed no explanation.

## The "how much faster" answer (use this if you don't remember a number)
"I improved report performance mainly through the data model: moving to a star schema, removing unused columns, and replacing calculated columns with measures. Pages that felt slow became responsive. For my portfolio project I measured it: [X] seconds down to [Y]." Never quote a number you can't defend.
