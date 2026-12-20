
libname credit "&project_dir.";

/* Identify first-year credit events */

proc sql;

    create table work.loan_events as

    select cohort_year,
           loan_id,

           sum(case
               when calendar_age between 1 and 12
               and not missing(delinquency_months)
               and delinquency_months >= 3
               then 1
               else 0
           end) as serious_delinquency_months,

           min(case
               when calendar_age between 1 and 12
               and not missing(delinquency_months)
               and delinquency_months >= 3
               then calendar_age
               else .
           end) as first_default_month,

           sum(case
               when calendar_age between 1 and 12
               and missing(delinquency_months)
               then 1
               else 0
           end) as unknown_status_months,

           sum(case
               when not missing(calendar_age)
               and calendar_age <= 12
               and zero_balance_code = '01'
               then 1
               else 0
           end) as prepayment_events,

           sum(case
               when not missing(calendar_age)
               and calendar_age <= 12
               and zero_balance_code = '96'
               then 1
               else 0
           end) as repurchase_events

    from work.perf_calendar

    group by cohort_year, loan_id;

quit;


/* Create preliminary event indicators */

data work.loan_events;

    set work.loan_events;

    observed_default =
        (serious_delinquency_months > 0);

    unknown_status =
        (unknown_status_months > 0);

    prepaid =
        (prepayment_events > 0);

    repurchased =
        (repurchase_events > 0);

run;


/* Summarize credit events by cohort */

proc sql;

    select cohort_year,

           count(*) as total_loans,

           sum(observed_default)
               as observed_defaults,

           sum(unknown_status)
               as unknown_status_loans,

           sum(prepaid)
               as prepaid_loans,

           sum(repurchased)
               as repurchased_loans

    from work.loan_events

    group by cohort_year;

quit;


/* Examine timing of first default */

proc freq data=work.loan_events;

    where observed_default = 1;

    tables cohort_year*first_default_month
           / norow nocol nopercent;

run;


/* Inspect examples of defaulted loans */

proc print data=work.loan_events(obs=20);

    where observed_default = 1;

run;
