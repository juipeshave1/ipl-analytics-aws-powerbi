# AWS pipeline: deploy guide (free-tier friendly)

**Flow:** S3 `raw/` upload -> EventBridge -> Step Functions -> Lambda (validate) -> Lambda (transform to Parquet) -> Athena check.

1. **S3:** create a bucket, e.g. `jui-ipl-pipeline`. Upload the two raw CSVs into `raw/` (run `data/download.sh` first).
2. **Lambda:** create function `ipl-pipeline` (Python 3.12, 1024 MB, 5 min timeout). Add the AWS managed layer **AWSSDKPandas-Python312**. Zip `lambda_handler.py` + `../python/etl.py` together and upload. Give its role S3 read/write on your bucket.
3. **Athena:** open the query editor, set a results location (`s3://YOUR-BUCKET/athena-results/`), replace `YOUR-BUCKET` in `athena_ddl.sql`, run it.
4. **Step Functions:** create a Standard state machine from `state_machine.asl.json`. Let the console create the role, then add permissions for invoking the Lambda and running Athena/Glue.
5. **Run it:** start an execution with `{"bucket": "jui-ipl-pipeline"}`. Check the graph turns green, then query `ipl.fact_match` in Athena.
6. **Trigger (optional):** EventBridge rule on S3 "Object Created" under `raw/` with the state machine as target. Add a CloudWatch alarm on `ExecutionsFailed`.
7. **Screenshot** the green execution graph and an Athena result for your README. Recruiters love seeing it work.

**Cost:** a few cents at most. **Delete the bucket and state machine when done if you want zero ongoing cost.**
**Honest note:** this was written to the AWS docs but I could not deploy it from here, so run it once and fix anything your account needs (IAM wording is the usual snag).
