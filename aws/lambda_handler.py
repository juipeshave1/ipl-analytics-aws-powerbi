"""One Lambda, two steps, called by Step Functions with {"step": "validate" | "transform", "bucket": "..."}.
Runtime: Python 3.12 + the AWS-managed layer "AWSSDKPandas-Python312" (gives pandas, pyarrow, awswrangler).
Package etl.py (from /python) alongside this file.
"""
import io
import awswrangler as wr
import pandas as pd
import etl  # clean_matches, clean_deliveries, build_star

RAW_M, RAW_D = "raw/matches_2008-2024.csv", "raw/deliveries_2008-2024.csv"

def lambda_handler(event, context):
    bucket, step = event["bucket"], event["step"]
    m = wr.s3.read_csv(f"s3://{bucket}/{RAW_M}")
    d = wr.s3.read_csv(f"s3://{bucket}/{RAW_D}")
    if step == "validate":
        d.columns = d.columns.str.strip()
        problems = []
        if m["id"].duplicated().any(): problems.append("duplicate match ids")
        if len(d) == 0: problems.append("deliveries file empty")
        if problems: raise ValueError("; ".join(problems))   # Step Functions routes this to the Fail branch
        return {"bucket": bucket, "matches": len(m), "deliveries": len(d)}
    if step == "transform":
        m, d = etl.clean_matches(m), etl.clean_deliveries(d)
        tables = etl.build_star(m, d)
        for name, t in tables.items():
            wr.s3.to_parquet(t, f"s3://{bucket}/curated/{name}/", dataset=True, mode="overwrite")
        return {"bucket": bucket, "tables": list(tables)}
    raise ValueError(f"unknown step {step}")
