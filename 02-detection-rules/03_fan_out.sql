-- Rule - 3 (High Value Fan-Out)
select
    date(t.txn_timestamp) as date,
    a.entity_id as entity_id,
    a.entity_name as entity_name,
    concat(t.sender_account,'-',t.from_bank) as sender_id,
    a.bank_name as bank_name,
    array_join(collect_list(cast(round(t.amount_paid_usd,2)as string)),', ') as individual_amount_paid,
    array_join(collect_list(t.payment_format),', ') as payment_format,
    count(*) as txn_count,
    count(distinct(concat(t.receiver_account,'-',t.to_bank))) as distinct_receiver,
    round(sum(t.amount_paid_usd),2) as total_amount_paid,
    sum(case when is_laundering = 1 then 1 else 0 end) as red_flags,
    round(sum(case when is_laundering = 1 then 1 else 0 end)/count(*)*100,2) as red_flags_pct
from hi_small_trans_usd t
join hi_small_accounts a
on t.from_bank = a.bank_id
and t.sender_account = a.account_number
where t.amount_paid_usd >= 10000
and payment_format = 'ACH'
group by 
    date,
    entity_id,
    entity_name,
    sender_id,
    bank_name
having txn_count <= 6
and distinct_receiver >= 2
and total_amount_paid >= 20000
order by red_flags desc;
