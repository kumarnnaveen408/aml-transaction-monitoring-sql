# AML Transaction Monitoring in SQL (IBM HI-Small Dataset)
SQL-based Anti-Money Laundering (AML) detection rules built in Databricks (Spark SQL) using the IBM AML `HI-Small` dataset. 
The project takes raw transaction and account data, converts 15 currencies into USD, and implements 6 rule-based monitoring scenarios to flag structuring, 
layering, and circular fund flows.
## Repository Layout
* [`01-eda/eda_ibm_aml_dataset.sql`](01-eda/eda_ibm_aml_dataset.sql) — Account ownership checks, payment format risk breakdown, Foreign exchange validation, and creation of the `hi_small_trans_usd` view.
* [`02-detection-rules/`](02-detection-rules/) — Individual SQL scripts for each AML detection rule (replace links below with your exact filenames):
  * [`01_structuring&smurfing.sql`](02-detection-rules/01_structuring&smurfing.sql) - (Structuring (Smurfing))
  * [`02_fan_in.sql`](02-detection-rules/02_fan_in.sql) — Fan-In (Gather)
  * [`03_fan_out.sql`](02-detection-rules/03_fan_out.sql) — Fan-Out (Scatter)
  * [`04-scatter-gather.sql`](02-detection-rules/04-scatter-gather.sql) — Scatter-Gather Layering
  * [`05-gather-scatter.sql`](02-detection-rules/05-gather-scatter.sql) — Gather-Scatter Layering
  * [`06-round-trip-layering.sql`](02-detection-rules/06-round-trip-layering.sql) — Round-Trip Layering (3-Hop & 5-Hop)
