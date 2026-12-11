# AML Transaction Monitoring in SQL (IBM HI-Small Dataset)
SQL-based Anti-Money Laundering (AML) detection rules built in Databricks (Spark SQL) using the IBM AML `HI-Small` dataset. 
The project takes raw transaction and account data, converts 15 currencies into USD, and implements 6 rule-based monitoring scenarios to flag structuring, 
layering, and circular fund flows.
## Repository Layout
* [`01-eda/eda_ibm_aml_dataset.sql`](01-eda/eda_ibm_aml_dataset.sql) — Account ownership checks, payment format risk breakdown, FX validation, and creation of the `hi_small_trans_usd` view.
* [`02-detection-rules/`](02-detection-rules/) — Individual SQL scripts for each AML detection rule (replace links below with your exact filenames):
  * `rule_01_...sql` — Structuring (Smurfing)
  * `rule_02_...sql` — Fan-In (Gather)
  * `rule_03_...sql` — Fan-Out (Scatter)
  * `rule_04_...sql` — Scatter-Gather Layering
  * `rule_05_...sql` — Gather-Scatter Layering
  * `rule_06a_...sql` — Round-Trip Layering (3-Hop)
  * `rule_06b_...sql` — Round-Trip Layering (5-Hop)
