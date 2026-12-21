-- Rule 6A: Round-Trip Layering (3-Hop)
with ach_txns as(
select 
    txn_timestamp,
    concat(sender_account,'-',from_bank) as sender_id,
    sender_account,
    from_bank,
    concat(receiver_account,'-',to_bank) as receiver_id,
    receiver_account,
    amount_paid_usd as amount_paid,
    amount_received_usd as amount_received,
    is_laundering
from hi_small_trans_usd
where payment_format = 'ACH'
)
select
    t1.txn_timestamp as txn_date,
    a.entity_id,
    a.entity_name,
    a.bank_name,
    t1.sender_id as accountA,
    t2.sender_id as accountB,
    t3.sender_id as accountC,
    t1.txn_timestamp as leg1_time,
    t3.txn_timestamp as leg3_time,
    round((unix_timestamp(t3.txn_timestamp) - unix_timestamp(t1.txn_timestamp)) / 3600, 2) as cycle_hours,
    round(t1.amount_paid, 2) as amount_sent_a,
    round(t2.amount_paid, 2) as amount_via_b,
    round(t3.amount_received, 2) as amount_returned_a,
    round(try_divide(t3.amount_received, t1.amount_paid), 2) as return_ratio,
    (t1.is_laundering + t2.is_laundering + t3.is_laundering) as total_red_flags
from ach_txns t1
join hi_small_accounts a
    on a.bank_id = t1.from_bank
    and a.account_number = t1.sender_account
join ach_txns t2
    on t1.receiver_id = t2.sender_id
    and t1.txn_timestamp <= t2.txn_timestamp
join ach_txns t3
    on t2.receiver_id = t3.sender_id
    and t3.receiver_id = t1.sender_id
    and t2.txn_timestamp <= t3.txn_timestamp
where t1.sender_id != t2.sender_id
and t2.sender_id != t3.sender_id
and t2.sender_id != t3.sender_id
and round((unix_timestamp(t3.txn_timestamp) - unix_timestamp(t1.txn_timestamp)) / 3600, 2) <= 172800
order by (t1.is_laundering + t2.is_laundering + t3.is_laundering) desc;
--------------------------------------------------------------------------------------------------------------------------------------------------------------------------

-- Rule 6B: Round-Trip Layering (4-Hop: A -> B -> C -> D -> A)
with ach_txns as (
    select
        txn_timestamp,
        concat(sender_account, '-', from_bank) as sender_id,
        sender_account,
        from_bank,
        concat(receiver_account, '-', to_bank) as receiver_id,
        receiver_account,
        amount_paid_usd as amount_paid,
        amount_received_usd as amount_received,
        is_laundering
    from hi_small_trans_usd
    where payment_format = 'ACH'
)
select
    t1.txn_timestamp as txn_date,
    a.entity_id,
    a.entity_name,
    a.bank_name,
    t1.sender_id as accountA,
    t2.sender_id as accountB,
    t3.sender_id as accountC,
    t4.sender_id as accountD,
    t1.txn_timestamp as leg1_time,
    t4.txn_timestamp as leg4_time,
    round((unix_timestamp(t4.txn_timestamp) - unix_timestamp(t1.txn_timestamp)) / 3600, 2) as cycle_hours,
    round(t1.amount_paid, 2) as amount_sent_a,
    round(t2.amount_paid, 2) as amount_via_b,
    round(t3.amount_paid, 2) as amount_via_c,
    round(t4.amount_received, 2) as amount_returned_a,
    round(try_divide(t4.amount_received, t1.amount_paid), 2) as return_ratio,
    (t1.is_laundering + t2.is_laundering + t3.is_laundering + t4.is_laundering) as total_red_flags
from ach_txns t1
join hi_small_accounts a
    on a.bank_id = t1.from_bank
    and a.account_number = t1.sender_account
join ach_txns t2
    on t1.receiver_id = t2.sender_id
    and t1.txn_timestamp <= t2.txn_timestamp
join ach_txns t3
    on t2.receiver_id = t3.sender_id
    and t2.txn_timestamp <= t3.txn_timestamp
join ach_txns t4
    on t3.receiver_id = t4.sender_id
    and t4.receiver_id = t1.sender_id
    and t3.txn_timestamp <= t4.txn_timestamp
where t1.sender_id not in (t2.sender_id, t3.sender_id, t4.sender_id)
    and t2.sender_id not in (t3.sender_id, t4.sender_id)
    and t3.sender_id != t4.sender_id
    and round((unix_timestamp(t4.txn_timestamp) - unix_timestamp(t1.txn_timestamp)) / 3600, 2) <= 48
order by total_red_flags desc;
-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------

-- Rule 6C: Round-Trip Layering (5-Hop)
with ach_txns as(
    select
        txn_timestamp,
        concat(sender_account,'-',from_bank) as sender_id,
        sender_account as sender_account_number,
        from_bank,
        concat(receiver_account,'-',to_bank) as receiver_id,
        amount_paid_usd as amount_paid,
        amount_received_usd as amount_received,
        is_laundering
    from hi_small_trans_usd
    where payment_format = 'ACH'
)
select 
    t1.txn_timestamp,
    a.entity_id,
    a.entity_name,
    a.bank_name,
    t1.sender_id as accountA,
    t2.sender_id as accountB,
    t3.sender_id as accountC,
    t4.sender_id as accountD,
    t5.sender_id as accountE,
    t1.txn_timestamp as leg_1_time,
    t5.txn_timestamp as leg_5_time,
    t1.amount_paid as amount_paid_a,
    t2.amount_paid as amount_via_b,
    t3.amount_paid as amount_via_c,
    t4.amount_paid as amount_via_d,
    t5.amount_paid as amount_returned_a,
    round((unix_timestamp(t5.txn_timestamp) - unix_timestamp(t1.txn_timestamp))/3600,2) as circulation_hours,
    round(try_divide(t5.amount_paid, t1.amount_paid),2) as pass_through_ratio,
    (t1.is_laundering+t2.is_laundering+t3.is_laundering+t4.is_laundering+t5.is_laundering) as total_red_flags
from ach_txns t1 
join ach_txns t2
    on t1.receiver_id = t2.sender_id
    and t1.txn_timestamp <= t2.txn_timestamp
join ach_txns t3
    on t2.receiver_id = t3.sender_id
    and t2.txn_timestamp <= t3.txn_timestamp
join ach_txns t4
    on t3.receiver_id = t4.sender_id
    and t3.txn_timestamp <= t4.txn_timestamp
join ach_txns t5
    on t4.receiver_id = t5.sender_id
    and t5.receiver_id = t1.sender_id
    and t4.txn_timestamp <= t5.txn_timestamp
join hi_small_accounts a
    on a.account_number = t1.sender_account_number
    and a.bank_id = t1.from_bank
where t1.sender_id not in (t2.sender_id,t3.sender_id,t4.sender_id,t5.sender_id)
and t2.sender_id not in (t3.sender_id,t4.sender_id,t5.sender_id)
and t3.sender_id not in (t4.sender_id,t5.sender_id)
and t4.sender_id != t5.sender_id  
order by (t1.is_laundering+t2.is_laundering+t3.is_laundering+t4.is_laundering+t5.is_laundering) desc;
-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------

-- Rule 6D: Round-Trip Layering (6-Hop: A -> B -> C -> D -> E -> F -> A)
with ach_txns as (
    select
        txn_timestamp,
        concat(sender_account, '-', from_bank) as sender_id,
        sender_account,
        from_bank,
        concat(receiver_account, '-', to_bank) as receiver_id,
        receiver_account,
        amount_paid_usd as amount_paid,
        amount_received_usd as amount_received,
        is_laundering
    from hi_small_trans_usd
    where payment_format = 'ACH'
)
select
    t1.txn_timestamp as txn_date,
    a.entity_id,
    a.entity_name,
    a.bank_name,
    t1.sender_id as accountA,
    t2.sender_id as accountB,
    t3.sender_id as accountC,
    t4.sender_id as accountD,
    t5.sender_id as accountE,
    t6.sender_id as accountF,
    t1.txn_timestamp as leg1_time,
    t6.txn_timestamp as leg6_time,
    round((unix_timestamp(t6.txn_timestamp) - unix_timestamp(t1.txn_timestamp)) / 3600, 2) as cycle_hours,
    round(t1.amount_paid, 2) as amount_sent_a,
    round(t2.amount_paid, 2) as amount_via_b,
    round(t3.amount_paid, 2) as amount_via_c,
    round(t4.amount_paid, 2) as amount_via_d,
    round(t5.amount_paid, 2) as amount_via_e,
    round(t6.amount_received, 2) as amount_returned_a,
    round(try_divide(t6.amount_received, t1.amount_paid), 2) as return_ratio,
    (t1.is_laundering + t2.is_laundering + t3.is_laundering + t4.is_laundering + t5.is_laundering + t6.is_laundering) as total_red_flags
from ach_txns t1
join hi_small_accounts a
    on a.bank_id = t1.from_bank
    and a.account_number = t1.sender_account
join ach_txns t2
    on t1.receiver_id = t2.sender_id
    and t1.txn_timestamp <= t2.txn_timestamp
join ach_txns t3
    on t2.receiver_id = t3.sender_id
    and t2.txn_timestamp <= t3.txn_timestamp
join ach_txns t4
    on t3.receiver_id = t4.sender_id
    and t3.txn_timestamp <= t4.txn_timestamp
join ach_txns t5
    on t4.receiver_id = t5.sender_id
    and t4.txn_timestamp <= t5.txn_timestamp
join ach_txns t6
    on t5.receiver_id = t6.sender_id
    and t6.receiver_id = t1.sender_id
    and t5.txn_timestamp <= t6.txn_timestamp
where t1.sender_id not in (t2.sender_id, t3.sender_id, t4.sender_id, t5.sender_id, t6.sender_id)
    and t2.sender_id not in (t3.sender_id, t4.sender_id, t5.sender_id, t6.sender_id)
    and t3.sender_id not in (t4.sender_id, t5.sender_id, t6.sender_id)
    and t4.sender_id not in (t5.sender_id, t6.sender_id)
    and t5.sender_id != t6.sender_id
    and round((unix_timestamp(t6.txn_timestamp) - unix_timestamp(t1.txn_timestamp)) / 3600, 2) <= 48
order by total_red_flags desc;


