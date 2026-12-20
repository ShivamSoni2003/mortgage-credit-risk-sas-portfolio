
libname credit "&project_dir.";

/* Identify the final observation for each loan */

proc sql;
    create table work.final_records as
    select p.cohort_year,
           p.loan_id,
           p.reporting_period,
           p.loan_age,
           p.delinquency_status,
           p.serious_delinquency,
           p.zero_balance_code,
           p.current_upb
    from credit.perf_clean as p
    inner join credit.loan_history as h
        on p.loan_id = h.loan_id
        and p.cohort_year = h.cohort_year
        and p.reporting_period = h.last_period;
quit;

/* Identify loans that stopped before age 12 */

data work.early_exits;
    set work.final_records;
    if loan_age < 12;
run;

/* Examine reasons for early exits */

proc freq data=work.early_exits;
    tables cohort_year * zero_balance_code
        / missing norow nocol nopercent;
run;

/* Examine final delinquency status */

proc freq data=work.early_exits;
    tables cohort_year * delinquency_status
        / missing norow nocol nopercent;
run;

/* Examine final reporting periods */

proc freq data=work.early_exits;
    tables cohort_year * reporting_period
        / missing norow nocol nopercent;
run;

/* Inspect individual loan records */

proc print data=work.early_exits(obs=20);
run;
