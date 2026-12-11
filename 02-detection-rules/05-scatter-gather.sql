-- Rule - 5: Scatter-Gather
with scatter_out as (
    select 
    date(txn_timestamp) as txn_date,
    concat(sender_account,'-',from_bank) as hub_id,
    sender_account as sender_account_number,
    from_bank as bank_id,
    min(txn_timestamp) as first_out_time,
    array_join(collect_list(payment_format),', ') as out_payment_format,
    array_join(collect_list(concat(receiver_account,'-',to_bank)),', ') as receiver_ids,
    count(distinct(concat(receiver_account,'-',to_bank))) as distinct_receivers,
    count(*) as out_txn_count,
    round(sum(amount_paid_usd),2) as total_amount_paid,
    sum(case when is_laundering = 1 then 1 else 0 end) as out_red_flags
from hi_small_trans_usd
where payment_format = 'ACH'
group by
    txn_date,
    hub_id,
    sender_account_number,
    from_bank
having distinct_receivers >= 2
), Gather_in as (
    select
    date(txn_timestamp) as txn_date,
    concat(receiver_account,'-',to_bank) as hub_id,
    receiver_account as receiver_account_number,
    to_bank as bank_id,
    max(txn_timestamp) as last_in_time,
    array_join(collect_list(payment_format),',') as in_payment_format,
    array_join(collect_list(concat(sender_account,'-',from_bank)),', ') as sender_ids,
    count(distinct(concat(sender_account,'-',from_bank))) as distinct_senders,
    count(*) as in_txn_count,
    sum(amount_received_usd) as total_amount_received,
    sum(case when is_laundering = 1 then 1 else 0 end) as in_red_flags
from hi_small_trans_usd
where payment_format = 'ACH'
group by 
    txn_date,
    hub_id,
    receiver_account_number,
    to_bank
having distinct_senders >= 2
)
select
    s.txn_date,
    a.entity_id,
    a.entity_name,
    a.bank_name,
    s.hub_id,
    s.receiver_ids,
    g.sender_ids,
    s.out_payment_format,
    g.in_payment_format,
    s.distinct_receivers,
    g.distinct_senders,
    s.out_txn_count,
    g.in_txn_count,
    s.total_amount_paid,
    g.total_amount_received,
    round((try_divide(g.total_amount_received,s.total_amount_paid)),2) as pass_through_ratio,
    round((unix_timestamp(g.last_in_time)-unix_timestamp(s.first_out_time))/3600,2) as turnover_hours,
    (s.out_red_flags+g.in_red_flags) as total_red_flags
from Scatter_out s
join Gather_in g
    on s.hub_id = g.hub_id
    and s.txn_date = g.txn_date
join hi_small_accounts a
    on s.sender_account_number = a.account_number
    and s.bank_id = a.bank_id
where try_divide(g.total_amount_received,s.total_amount_paid) between 0.5 and 2
and (unix_timestamp(g.last_in_time)-unix_timestamp(s.first_out_time))/3600 >= 0
order by total_red_flags desc;



