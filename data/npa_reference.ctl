load data
characterset AL32UTF8
replace
into table stg_npa_op1_reference
fields terminated by ',' optionally enclosed by '"'
trailing nullcols
(source_row char(10), agency_name char(400), pickup_raw char(50))
