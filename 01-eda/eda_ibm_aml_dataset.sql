-- Account Ownership and Entity Type
select entity_id,entity_name,count(*) as cnt from hi_small_accounts
group by entity_id, entity_name
order by cnt desc;

-- Payment format with highest laundering rate
select 
    payment_format, 
    count(*) as txn_count, 
    sum(case when is_laundering =1 then 1 else 0 end) as laundering, 
    round((sum(case when is_laundering =1 then 1 else 0 end)/count(*))*100,2) as laundering_pct
from hi_small_trans
group by payment_format
order by laundering_pct desc;

-- Currency vs. Amount Consistency Check (FX & Data Integrity Validation)
SELECT
    CASE 
        WHEN receiving_currency = payment_currency THEN 'Same Currency'
        ELSE 'Different Currency'
    END AS currency_status,
    CASE
        WHEN amount_received = amount_paid THEN 'Same Amount'
        ELSE 'Different Amount'
    END AS amount_status,
    COUNT(*) AS total_txns,
    SUM(CASE WHEN is_laundering = 1 THEN 1 ELSE 0 END) AS laundering_txns,
    ROUND((SUM(CASE WHEN is_laundering = 1 THEN 1 ELSE 0 END) / COUNT(*)) * 100, 2) AS laundering_rate_pct
FROM hi_small_trans
GROUP BY 1, 2
ORDER BY 1, 2;

-- Currency Pair Concentration & Laundering Volume
SELECT 
    payment_currency,
    receiving_currency, 
    COUNT(*) AS total_txns, 
    SUM(CASE WHEN is_laundering = 1 THEN 1 ELSE 0 END) AS laundering_txns,
    ROUND((SUM(CASE WHEN is_laundering = 1 THEN 1 ELSE 0 END) / COUNT(*)) * 100, 2) AS laundering_rate_pct
FROM hi_small_trans
GROUP BY 1, 2
ORDER BY laundering_txns DESC;

-- Standardization of 15 fiat currencies to USD with fixed forex rates so threshold based detection rule is applied uniformly
CREATE OR REPLACE VIEW hi_small_trans_usd AS
SELECT 
    txn_timestamp,
    from_bank,
    sender_account,
    to_bank,
    receiver_account,
    amount_received,
    receiving_currency,
    amount_paid,
    payment_currency,
    payment_format,
    is_laundering,
    ROUND(CASE receiving_currency
        WHEN 'US Dollar'       THEN amount_received * 1.0000
        WHEN 'Euro'            THEN amount_received * 1.0983
        WHEN 'UK Pound'        THEN amount_received * 1.3101
        WHEN 'Canadian Dollar' THEN amount_received * 0.6981
        WHEN 'Australian Dollar' THEN amount_received * 0.6641
        WHEN 'Swiss Franc'     THEN amount_received * 1.1919
        WHEN 'Yuan'            THEN amount_received * 0.1500
        WHEN 'Yen'             THEN amount_received * 0.0063
        WHEN 'Rupee'           THEN amount_received * 0.0108
        WHEN 'Mexican Peso'    THEN amount_received * 0.0525
        WHEN 'Ruble'           THEN amount_received * 0.0122
        WHEN 'Brazil Real'     THEN amount_received * 0.1681
        WHEN 'Saudi Riyal'     THEN amount_received * 0.2663
        WHEN 'Shekel'          THEN amount_received * 0.2993
        WHEN 'Bitcoin'         THEN amount_received * 55674.02
        ELSE amount_received
    END, 2) AS amount_received_usd,
    ROUND(CASE payment_currency
        WHEN 'US Dollar'       THEN amount_paid * 1.0000
        WHEN 'Euro'            THEN amount_paid * 1.0983
        WHEN 'UK Pound'        THEN amount_paid * 1.3101
        WHEN 'Canadian Dollar' THEN amount_paid * 0.6981
        WHEN 'Australian Dollar' THEN amount_paid * 0.6641
        WHEN 'Swiss Franc'     THEN amount_paid * 1.1919
        WHEN 'Yuan'            THEN amount_paid * 0.1500
        WHEN 'Yen'             THEN amount_paid * 0.0063
        WHEN 'Rupee'           THEN amount_paid * 0.0108
        WHEN 'Mexican Peso'    THEN amount_paid * 0.0525
        WHEN 'Ruble'           THEN amount_paid * 0.0122
        WHEN 'Brazil Real'     THEN amount_paid * 0.1681
        WHEN 'Saudi Riyal'     THEN amount_paid * 0.2663
        WHEN 'Shekel'          THEN amount_paid * 0.2993
        WHEN 'Bitcoin'         THEN amount_paid * 55674.02
        ELSE amount_paid
    END, 2) AS amount_paid_usd
FROM hi_small_trans;


-- USD Amount Distribution: Legitimate vs. Laundering Transactions
SELECT 
    is_laundering,
    COUNT(*) AS total_txns,
    ROUND(MIN(amount_paid_usd), 2) AS min_usd,
    ROUND(PERCENTILE_APPROX(amount_paid_usd, 0.50), 2) AS median_usd,
    ROUND(PERCENTILE_APPROX(amount_paid_usd, 0.75), 2) AS p75_usd,
    ROUND(PERCENTILE_APPROX(amount_paid_usd, 0.90), 2) AS p90_usd,
    ROUND(MAX(amount_paid_usd), 2) AS max_usd
FROM hi_small_trans_usd
GROUP BY is_laundering;






