load data
characterset AL32UTF8
replace
into table stg_lost_found_raw
fields terminated by ',' optionally enclosed by '"'
trailing nullcols
(response_code char(200), experience char(200), category_code char(200), zone_code char(200),
 channel_code char(200), recovery_band char(200), claim_outcome char(200), requested_feature char(200))
