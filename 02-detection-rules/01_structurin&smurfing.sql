-- 5000-9999.9 is the optimal range for catching most of the ML structuring attempts (based on Trial & Error)
-- Rule 1A
create or replace view txn_count_btn_2_n_30 as
select
    date(t.txn_timestamp) as txn_date,
    t.sender_account as sender_account,
    concat(t.sender_account,'-',a.bank_id) as sender_id,
    a.entity_id as entity_id,
    a.entity_name as entity_name,
    a.bank_name as bank_name,
    a.bank_id as bank_id,
    count(*) as txn_count,
    round(sum(t.amount_paid_usd),2) as total_amount_paid,
    sum(case when is_laundering = 1 then 1 else 0 end) as red_flags,
    round((red_flags/txn_count)*100,2) as red_flags_per_txn
from hi_small_trans_usd t
join hi_small_accounts a
on t.from_bank=a.bank_id
and t.sender_account = a.account_number
where t.amount_paid_usd between 5000 and 9999.9
group by txn_date,sender_account,sender_id,bank_id,bank_name,entity_id,entity_name
having txn_count between 2 and 30
and total_amount_paid >= 10000
order by red_flags desc;

-- Rule 1B
select 
    date(t.txn_timestamp) as txn_date,
    a.entity_id as entity_id,
    a.entity_name as entity_name,
    concat(t.receiver_account, '-', t.to_bank) as receiver_id,
    t.to_bank as to_bank,
    a.bank_name as bank_name,
    t.receiver_account as receiver_account,
    count(t.receiver_account) as no_of_deposits,
    count(distinct concat(t.sender_account, '-', t.from_bank)) as distinct_senders,
    round(sum(t.amount_received_usd), 2) as total_amount_received,
    sum(case when t.is_laundering = 1 then 1 else 0 end) as red_flags,
    round((sum(case when t.is_laundering = 1 then 1 else 0 end) / count(t.receiver_account)) * 100, 2) as red_flag_pct
from hi_small_trans_usd t
join hi_small_accounts a
    on t.to_bank = a.bank_id
    and t.receiver_account = a.account_number
where t.amount_received_usd between 5000 and 9999.9
group by txn_date, entity_id, entity_name, receiver_id, to_bank, bank_name, receiver_account
having round(sum(t.amount_received_usd),2) > 10000
and distinct_senders >= 2
order by red_flags desc;
