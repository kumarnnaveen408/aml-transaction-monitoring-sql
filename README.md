# AML Transaction Monitoring in SQL (IBM HI-Small Dataset)
SQL-based Anti-Money Laundering (AML) detection rules built in Databricks (Spark SQL) using the IBM AML `HI-Small` dataset. 
The project takes raw transaction and account data, converts 15 currencies into USD, and implements 6 rule-based monitoring scenarios to flag structuring, 
layering, and circular fund flows.
## Repository Layout
* [`01-eda/eda_ibm_aml_dataset.sql`](01-eda/eda_ibm_aml_dataset.sql) — Account ownership checks, payment format risk breakdown, Foreign exchange validation, and creation of the `hi_small_trans_usd` view.
* [`02-detection-rules/`](02-detection-rules/) — Individual SQL scripts for each AML detection rule (replace links below with your exact filenames):
  * [`01_structuring&smurfing.sql`](02-detection-rules/01_structurin&smurfing.sql) - (Structuring (Smurfing))
  * [`02_fan_in.sql`](02-detection-rules/02_fan_in.sql) — Fan-In (Gather)
  * [`03_fan_out.sql`](02-detection-rules/03_fan_out.sql) — Fan-Out (Scatter)
  * [`04-gather-scatter.sql`](02-detection-rules/04-gather-scatter.sql) — Gather-Scatter Layering
  * [`05-scatter-gather.sql`](02-detection-rules/05-scatter-gather.sql) — Scatter-Gather Layering
  * [`06-round-trip-layering.sql`](02-detection-rules/06-round-trip-layering.sql) — Round-Trip Layering (3-Hop & 5-Hop)
## Data Preparation & EDA (`01-eda/`)
Before writing rules, I ran four checks on `hi_small_accounts` and `hi_small_trans`:
1. **Multi-account ownership:** Grouped `hi_small_accounts` by `entity_id` and `entity_name` to see how many accounts single individuals or companies hold across banks.
2. **Laundering rate by payment format:** Calculated the percentage of `is_laundering = 1` transactions per payment type to identify which payment formats carry the highest illicit concentration.
3. **FX & amount consistency:** Checked whether `receiving_currency = payment_currency` matched `amount_received = amount_paid` on raw records.
4. **USD standardization (`hi_small_trans_usd`):** Converted 15 currencies (including EUR, GBP, INR, and Bitcoin) into `amount_received_usd` and `amount_paid_usd` so dollar thresholds apply consistently across all rules.
5. **USD amount distribution:** Compared min, median, 75th percentile, 90th percentile, and max USD transaction amounts between legitimate (`is_laundering = 0`) and illicit (`is_laundering = 1`) transfers to calibrate monetary thresholds.
