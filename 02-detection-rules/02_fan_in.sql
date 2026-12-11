-- Rule 2 (High-Value Fan-In)
select 
    date(t.txn_timestamp) as txn_date,
    a.entity_id as entity_id,
    a.entity_name as entity_name,
    concat(t.receiver_account, '-', a.bank_id) as receiver_id,
    a.bank_name as bank_name,
    array_join(collect_list(cast(round(t.amount_received_usd, 2) as string)), ', ') as individual_amounts_usd,
    array_join(collect_list(t.payment_format),', ') as payment_format,
    count(*) as txn_count,
    count(distinct concat(t.sender_account, '-', t.from_bank)) as distinct_senders,
    round(sum(t.amount_received_usd), 2) as total_amount_received,
    sum(case when t.is_laundering = 1 then 1 else 0 end) as red_flags,
    round((sum(case when t.is_laundering = 1 then 1 else 0 end) / count(*)) * 100, 2) as red_flags_pct
from hi_small_trans_usd t
join hi_small_accounts a
    on a.bank_id = t.to_bank
    and a.account_number = t.receiver_account
where t.amount_received_usd >= 10000
and t.payment_format = 'ACH'
group by 
    date(t.txn_timestamp),
    a.entity_id,
    a.entity_name,
    concat(t.receiver_account, '-', a.bank_id),
    a.bank_name,
    t.payment_format
having total_amount_received >= 20000
and txn_count <= 4
and distinct_senders >= 2
order by red_flags desc;
