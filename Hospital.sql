create database Hospital;

use Hospital;

select*from hospital_general_info;
select*from inpatient_2011_work;
select*from inpatient_2012_work;
select*from inpatient_2013_work;
select*from outpatient_charges_2011;
select*from outpatient_charges_2012;
select*from outpatient_charges_2013;

---------------------------------------------------------------------------------------------------------------------------------------------------

alter table inpatient_2011_work alter column provider_id varchar(50) not null;
alter table inpatient_2012_work alter column provider_id varchar(50) not null;
alter table inpatient_2013_work alter column provider_id varchar(50) not null;

---------------------------------------------------------------------------------------------------------------------------------------------------

select provider_id 
from inpatient_2011_work 
where provider_id not in (select provider_id from hospital_general_info);

insert into hospital_general_info(provider_id)
select distinct provider_id from inpatient_2011_work
where provider_id not in (select provider_id from hospital_general_info);

alter table inpatient_2011_work
add constraint fk_provider_id_inpatient_2011
foreign key (provider_id)
references hospital_general_info(provider_id);

select provider_id 
from inpatient_2012_work 
where provider_id not in (select provider_id from hospital_general_info);

insert into hospital_general_info(provider_id)
select distinct provider_id from inpatient_2012_work
where provider_id not in (select provider_id from hospital_general_info);

alter table inpatient_2012_work
add constraint fk_provider_id_inpatient_2012
foreign key (provider_id)
references hospital_general_info(provider_id);

select provider_id 
from inpatient_2013_work 
where provider_id not in (select provider_id from hospital_general_info);

insert into hospital_general_info(provider_id)
select distinct provider_id from inpatient_2013_work
where provider_id not in (select provider_id from hospital_general_info);

alter table inpatient_2013_work
add constraint fk_provider_id_inpatient_2013
foreign key (provider_id)
references hospital_general_info(provider_id);

---------------------------------------------------------------------------------------------------------------------------------------------------

select count(provider_id) from hospital_general_info;
select count(provider_id) from inpatient_2011_work;
select count(provider_id) from inpatient_2012_work;
select count(provider_id) from inpatient_2013_work;

---------------------------------------------------------------------------------------------------------------------------------------------------

alter table outpatient_charges_2011 alter column provider_id varchar(50) not null;
alter table outpatient_charges_2012 alter column provider_id varchar(50) not null;
alter table outpatient_charges_2013 alter column provider_id varchar(50) not null;

---------------------------------------------------------------------------------------------------------------------------------------------------

select provider_id 
from outpatient_charges_2011
where provider_id not in (select provider_id from hospital_general_info);

insert into hospital_general_info(provider_id)
select distinct provider_id from outpatient_charges_2011
where provider_id not in (select provider_id from hospital_general_info);

alter table outpatient_charges_2011
add constraint fk_provider_id_outpatient_2011
foreign key (provider_id)
references hospital_general_info(provider_id);

select provider_id 
from outpatient_charges_2012
where provider_id not in (select provider_id from hospital_general_info);

insert into hospital_general_info(provider_id)
select distinct provider_id from outpatient_charges_2012
where provider_id not in (select provider_id from hospital_general_info);

alter table outpatient_charges_2012
add constraint fk_provider_id_outpatient_2012
foreign key (provider_id)
references hospital_general_info(provider_id);

select provider_id 
from outpatient_charges_2013
where provider_id not in (select provider_id from hospital_general_info);

insert into hospital_general_info(provider_id)
select distinct provider_id from outpatient_charges_2013
where provider_id not in (select provider_id from hospital_general_info);

alter table outpatient_charges_2013
add constraint fk_provider_id_outpatient_2013
foreign key (provider_id)
references hospital_general_info(provider_id);

---------------------------------------------------------------------------------------------------------------------------------------------------

select count(provider_id) from outpatient_charges_2011;
select count(provider_id) from outpatient_charges_2012;
select count(provider_id) from outpatient_charges_2013;

--1. average outpatient(inclusive of copayments) and inpatient medicare payments ranked per provider for each year of available data----------
with outpatient_combined as (
    select provider_id, '2011' as year, (average_estimated_submitted_charges+average_total_payments) as payment_amount from outpatient_charges_2011
    union all
    select provider_id, '2012' as year, (average_estimated_submitted_charges+average_total_payments) as payment_amount from outpatient_charges_2012
    union all
    select provider_id, '2013' as year, (average_estimated_submitted_charges+average_total_payments) as payment_amount from outpatient_charges_2013
),
inpatient_combined AS (
    select provider_id, '2011' as year, average_medicare_payments as payment_amount from inpatient_2011_work
    union all
    select provider_id, '2012' as year, average_medicare_payments as payment_amount from inpatient_2012_work
    union all
    select provider_id, '2013' as year, average_medicare_payments as payment_amount from inpatient_2013_work
),
outpatient_ranked as (
    select
        provider_id,
        year,
        avg(payment_amount) as avg_outpatient_payment,
        rank() over (partition by year order by avg(payment_amount) desc) as rank_outpatient
    from outpatient_combined
    group by provider_id, year
),
inpatient_ranked as (
    select 
        provider_id,
        year,
        avg(payment_amount) AS avg_inpatient_payment,
        rank() over (partition by year order by avg(payment_amount) desc) as rank_inpatient
    from inpatient_combined
    group by provider_id, year
)
select
    coalesce(o.provider_id, i.provider_id) as provider_id,
	coalesce(o.year, i.year) as year,
    o.avg_outpatient_payment,
    o.rank_outpatient,
    i.avg_inpatient_payment,
    i.rank_inpatient
from outpatient_ranked o
full join inpatient_ranked i on o.provider_id = i.provider_id and o.year = i.year
order by year, o.rank_outpatient, i.rank_inpatient;

--2. time series analysis on the average charge on different APC services per provider over the three years-----------------------
select 
    provider_id,
    apc,
    year,
    avg_charge
from (
select
    provider_id,
    apc,
    '2011' as year,
    average_estimated_submitted_charges as avg_charge
from outpatient_charges_2011
union all
select
    provider_id,
    apc,
    '2012' as year,
    average_estimated_submitted_charges as avg_charge
from outpatient_charges_2012
union all
select
    provider_id,
    apc,
    '2013' as year,
    average_estimated_submitted_charges as avg_charge
from outpatient_charges_2013
) combined
order by provider_id, apc, year;

------------------------------------------------------------------same as above--------------------------------------------------------------------
with combined_outpatient as (
select
    provider_id,
    apc,
    '2011' as year,
    average_estimated_submitted_charges as avg_charge
from outpatient_charges_2011
union all
select
    provider_id,
    apc,
    '2012' as year,
    average_estimated_submitted_charges as avg_charge
from outpatient_charges_2012
union all
select
    provider_id,
    apc,
    '2013' as year,
    average_estimated_submitted_charges as avg_charge
from outpatient_charges_2013
)
select 
    provider_id,
    apc,
	year,
    avg(avg_charge) as avg_provider_apc_charge
from combined_outpatient
group by provider_id, apc, year
order by apc;

---------------------------------------------------------------------------------------------------------------------------------------------------
--3. Filter APCs containing 'EM' or known emergency codes
select * from (
    select 
        h.provider_id,
        h.hospital_name,
        h.state,
        o.apc,
        o.average_total_payments,
        '2011' as year,
        rank() over (partition by h.state order by o.average_total_payments asc) as affordability_rank
    from hospital_general_info h
    join outpatient_charges_2011 o on h.provider_id = o.provider_id
    where h.emergency_services = 'true'

    union all

    select 
        h.provider_id,
        h.hospital_name,
        h.state,
        o.apc,
        o.average_total_payments,
        '2012' as year,
        rank() over (partition by h.state order by o.average_total_payments asc) as affordability_rank
    from hospital_general_info h
    join outpatient_charges_2012 o on h.provider_id = o.provider_id
    where h.emergency_services = 'true'

    union all

    select 
        h.provider_id,
        h.hospital_name,
        h.state,
        o.apc,
        o.average_total_payments,
        '2013' as year,
        rank() over (partition by h.state order by o.average_total_payments asc) as affordability_rank
    from hospital_general_info h
    join outpatient_charges_2013 o on h.provider_id = o.provider_id
    where h.emergency_services = 'true'
) t
order by state, year, affordability_rank;

---------------------------------------------------------------------------------------------------------------------------------------------------
--4. Top 10 inpatient ICD10 diagnoses by state
select * from ICD10;

exec sp_rename 'ICD10.Code_Range', 'icd_category_range', 'column';
exec sp_rename 'ICD10.Section', 'section', 'column';

---CREATING NEW COLUMNS FOR THE INPATIENT AND ICD10 TABLES
alter table inpatient_2011_work add icd_category_range varchar(50);
alter table inpatient_2012_work add icd_category_range varchar(50);
alter table inpatient_2013_work add icd_category_range varchar(50);

-- Create columns for easier comparison
alter table ICD10 add range_start varchar(5);
alter table ICD10 add range_end varchar(5);

-- Populate them (assumes format is like 'A00-B99')
select *
from ICD10
where charindex('-', icd_category_range) = 0 or icd_category_range is null;

update ICD10
set 
    range_start = left(icd_category_range, charindex ('–', icd_category_range) - 1),
    range_end = right(icd_category_range, len(icd_category_range) - charindex('–', icd_category_range))
where icd_category_range like '%–%';

---Updating the inpatient tables
--2011
update i
set i.icd_category_range = ic.icd_category_range
from inpatient_2011_work i
join ICD10 ic
    on i.icd_category between ic.range_start and ic.range_end;

--2012
update i
set i.icd_category_range = ic.icd_category_range
from inpatient_2012_work i
join ICD10 ic
    on i.icd_category between ic.range_start and ic.range_end;

--2013
update i
set i.icd_category_range = ic.icd_category_range
from inpatient_2013_work i
join ICD10 ic
    on i.icd_category between ic.range_start and ic.range_end;

select * from inpatient_2011_work;
select * from inpatient_2012_work;
select * from inpatient_2013_work;

---Adding icd_category_range as foreign key to inpatient tables from ICD10
alter table inpatient_2011_work alter column icd_category_range nvarchar(50) not null;
alter table inpatient_2012_work alter column icd_category_range nvarchar(50) not null;
alter table inpatient_2013_work alter column icd_category_range nvarchar(50) not null;

alter table inpatient_2011_work
add constraint fk_icd_range_inpatient_2013
foreign key (icd_category_range)
references ICD10(icd_category_range);

alter table inpatient_2012_work
add constraint fk_icd_range_inpatient_201
foreign key (icd_category_range)
references ICD10(icd_category_range);

alter table inpatient_2013_work
add constraint fk_icd_range_inpatient_2013
foreign key (icd_category_range)
references ICD10(icd_category_range);

--Solution
with inpatient_all as (
    select provider_id, icd_category_range, provider_state as state, '2011' as year
    from inpatient_2011_work
    union all
    select provider_id, icd_category_range, provider_state as state, '2012' as year
    from inpatient_2012_work
    union all
    select provider_id, icd_category_range, provider_state as state, '2013' as year
    from inpatient_2013_work
),
diagnosis_counts as (
    select 
        ia.state,
        ia.icd_category_range,
        ic.section,
        count(*) as diagnosis_count,
        ia.year
    from inpatient_all ia
    left join ICD10 ic on ia.icd_category_range = ic.icd_category_range
    group by ia.state, ia.icd_category_range, ic.section, ia.year
),
ranked_diagnoses as (
    select 
        *,
        rank() over (partition by state, year order by diagnosis_count desc) as diag_rank
    from diagnosis_counts
)
select *
from ranked_diagnoses
where diag_rank <= 10
order by state, year, diag_rank;