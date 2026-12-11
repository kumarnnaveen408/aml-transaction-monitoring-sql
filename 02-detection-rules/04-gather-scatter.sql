-- Rule 4 (Gather Scatter)
with gather_in as (
    select date(txn_timestamp) as date,
    concat(receiver_account,'-',to_bank) as hub_id,
    receiver_account as account_number,
    to_bank as bank_id,
    min(txn_timestamp) as first_in_time,
    array_join(collect_list(concat(sender_account,'-',from_bank)),', ') as sender_ids,
    count(*) as in_txn_count,
    array_join(collect_list(payment_format),', ') as in_payment_format,
    count(distinct(concat(sender_account,'-',from_bank))) as distinct_senders,
    round(sum(amount_received_usd),2) as total_amount_received,
    sum(case when is_laundering = 1 then 1 else 0 end) as red_flags
from hi_small_trans_usd
where payment_format = 'ACH'
group by date,hub_id,account_number,bank_id
having distinct_senders >= 2
), 
scatter_out as (
    select date(txn_timestamp) as date,
       concat(sender_account,'-',from_bank) as hub_id,
       max(txn_timestamp) as last_out_time,
       array_join(collect_list(concat(receiver_account,'-',to_bank)),', ') as receiver_ids,
       count(*) as out_txn_count,
       array_join(collect_list(payment_format),', ') as out_payment_format,
       count(distinct(concat(receiver_account,'-',to_bank))) as distinct_receivers,
       round(sum(amount_paid_usd),2) as total_amount_paid,
       sum(case when is_laundering = 1 then 1 else 0 end) as red_flags
from hi_small_trans_usd
where payment_format = 'ACH'
group by date,hub_id
having distinct_receivers >= 2
)
select g.date,
       a.entity_id,
       a.entity_name,
       g.hub_id,
       a.bank_name,
       g.account_number,
       g.sender_ids,
       s.receiver_ids,
       g.in_payment_format,
       s.out_payment_format,
       g.distinct_senders,
       s.distinct_receivers,
       g.in_txn_count,
       s.out_txn_count,
       g.total_amount_received,
       s.total_amount_paid,
       round(try_divide(s.total_amount_paid,g.total_amount_received),2) as pass_through_ratio,
       round((unix_timestamp(s.last_out_time) - unix_timestamp(g.first_in_time))/3600,2) as turnover_hours,
       round(s.red_flags+g.red_flags,2) as total_red_flags
from gather_in g
join scatter_out s
    on g.hub_id = s.hub_id
    and g.date = s.date
join hi_small_accounts a
    on g.account_number = a.account_number
    and g.bank_id = a.bank_id
where round(try_divide(s.total_amount_paid,g.total_amount_received),2) between 0.5 and 2
and round((unix_timestamp(s.last_out_time) - unix_timestamp(g.first_in_time))/3600,2) >= 0
order by total_red_flags desc;



