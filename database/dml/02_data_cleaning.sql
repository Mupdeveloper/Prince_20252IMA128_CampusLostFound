-- Student Name: Mukunzi Prince | Student ID: 20252IMA128 | Group: B | Project: Campus Lost and Found Management System
-- These staging tables are dedicated to a single operator and one import batch.
declare
  cursor c_raw is
    select rowidtochar(r.rowid) as source_row,
           upper(trim(response_code)) as response_code, upper(trim(experience)) as experience,
           upper(trim(category_code)) as category_code, upper(trim(zone_code)) as zone_code,
           upper(trim(channel_code)) as channel_code, upper(trim(recovery_band)) as recovery_band,
           upper(trim(claim_outcome)) as claim_outcome, upper(trim(requested_feature)) as requested_feature
    from stg_lost_found_raw r
    order by r.rowid;
  type t_rows is table of c_raw%rowtype index by pls_integer;
  l_batch t_rows;
  l_valid t_rows;
  l_bad boolean;
  l_error_idx pls_integer;
  e_bulk_errors exception;
  pragma exception_init(e_bulk_errors, -24381);
begin
  delete from etl_reject;
  delete from stg_lost_found_clean;
  open c_raw;
  loop
    fetch c_raw bulk collect into l_batch limit 100;
    exit when l_batch.count = 0;
    l_valid.delete;
    for i in 1 .. l_batch.count loop
      l_bad := l_batch(i).response_code is null
        or not regexp_like(l_batch(i).response_code, '^[A-Z0-9-]{1,24}$')
        or nvl(l_batch(i).experience,'?') not in ('LOST','FOUND','BOTH','NEITHER')
        or nvl(l_batch(i).category_code,'?') not in ('CARDS','KEYS','BOOKS','BAGS','ELECTRONICS','OTHER')
        or nvl(l_batch(i).zone_code,'?') not in ('LIB','ADMIN','LAB','CAF','SPORT','OTHER')
        or nvl(l_batch(i).channel_code,'?') not in ('CHAT','NOTICEBOARD','OFFICE','NONE','OTHER')
        or nvl(l_batch(i).recovery_band,'?') not in ('UNDER_24H','ONE_TO_SEVEN_DAYS','OVER_SEVEN_DAYS','UNRECOVERED','NA')
        or nvl(l_batch(i).claim_outcome,'?') not in ('RESOLVED','UNRESOLVED','NA')
        or nvl(l_batch(i).requested_feature,'?') not in ('SEARCH','ALERTS','CLAIM_TRACKING','DASHBOARD','OTHER');
      if l_bad then
        insert into etl_reject (source_row, reason)
        values (l_batch(i).source_row, 'Invalid identifier or closed-choice response');
      else
        l_valid(l_valid.count + 1) := l_batch(i);
      end if;
    end loop;
    if l_valid.count > 0 then
      begin
        forall i in 1 .. l_valid.count save exceptions
          insert into stg_lost_found_clean values (
            l_valid(i).response_code, l_valid(i).experience, l_valid(i).category_code,
            l_valid(i).zone_code, l_valid(i).channel_code, l_valid(i).recovery_band,
            l_valid(i).claim_outcome, l_valid(i).requested_feature
          );
      exception
        when e_bulk_errors then
          for err in 1 .. sql%bulk_exceptions.count loop
            if sql%bulk_exceptions(err).error_code <> 1 then
              raise;
            end if;
            l_error_idx := sql%bulk_exceptions(err).error_index;
            insert into etl_reject (source_row, reason)
            values (l_valid(l_error_idx).source_row, 'Duplicate response code');
          end loop;
      end;
    end if;
  end loop;
  close c_raw;
end;
/
select reason, count(*) as row_count from etl_reject group by reason order by reason;
select count(*) as cleaned_survey_rows from stg_lost_found_clean;
