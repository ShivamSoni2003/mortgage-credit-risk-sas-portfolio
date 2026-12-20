
libname credit "&project_dir.";

/* Identify origination loans without performance coverage */

proc sql;
    select o.loan_id,
           o.cohort_year,
           o.first_payment_date,
           o.credit_score,
           o.original_upb

    from credit.orig_clean as o

    left join work.window_summary as w
        on o.loan_id = w.loan_id
        and o.cohort_year = w.cohort_year

    where missing(w.loan_id);
quit;


/* Identify the last performance record for each loan */

proc sql;
    create table work.last_performance as

    select loan_id,
           cohort_year,
           max(reporting_period) as last_period

    from work.perf_calendar

    group by cohort_year, loan_id;
quit;


/* Attach final performance information */

proc sql;
    create table work.incomplete_loans as

    select w.*,
           p.reporting_period,
           p.delinquency_status,
           p.zero_balance_code,
           p.current_upb,
           p.modification_flag

    from work.window_summary as w

    inner join work.last_performance as l
        on w.loan_id = l.loan_id
        and w.cohort_year = l.cohort_year

    inner join work.perf_calendar as p
        on l.loan_id = p.loan_id
        and l.cohort_year = p.cohort_year
        and l.last_period = p.reporting_period

    where w.complete_window = 0;
quit;


/* Check incomplete loan counts */

proc sql;
    select cohort_year,
           count(*) as total_records,
           count(distinct loan_id) as unique_loans

    from work.incomplete_loans

    group by cohort_year;
quit;


/* Examine final delinquency and termination codes */

proc freq data=work.incomplete_loans;
    tables cohort_year*zero_balance_code
           cohort_year*delinquency_status
           cohort_year*reporting_period
           / missing norow nocol nopercent;
run;


/* Examine loans with zero observed months */

proc print data=work.incomplete_loans(obs=30);
    where observed_months = 0;

    var loan_id cohort_year
        min_age max_age observed_months
        reporting_period delinquency_status
        zero_balance_code current_upb;
run;
