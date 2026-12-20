
/* Assign permanent library */

libname credit "&project_dir.";

/* Check unique loan identifiers */

proc sql;

    select
        count(*) as total_records,
        count(distinct loan_id) as unique_loans,
        sum(missing(loan_id)) as missing_loan_ids,
        count(loan_id) - count(distinct loan_id)
            as duplicate_records
    from credit.orig_clean;

quit;

/* Identify duplicated loan IDs */

proc sql;

    select loan_id,
           count(*) as occurrences
    from credit.orig_clean
    where not missing(loan_id)
    group by loan_id
    having count(*) > 1;

quit;
