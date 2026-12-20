
libname credit "&project_dir.";

/* Identify non-prepayment terminations */

data work.other_terminations;

    set work.perf_calendar;

    where not missing(zero_balance_code)
      and zero_balance_code ne '01'
      and not missing(calendar_age)
      and calendar_age <= 12;

run;


/* Examine termination codes */

proc freq data=work.other_terminations;

    tables zero_balance_code
           cohort_year * zero_balance_code
           zero_balance_code * delinquency_status
           / missing norow nocol nopercent;

run;


/* Summarize termination characteristics */

proc sql;

    select zero_balance_code,

           count(*) as total_records,

           count(distinct loan_id)
               as unique_loans,

           sum(serious_delinquency = 1)
               as serious_delinquency_records,

           sum(missing(serious_delinquency))
               as unknown_delinquency,

           sum(current_upb = 0)
               as zero_balance_records,

           min(calendar_age)
               as earliest_month,

           max(calendar_age)
               as latest_month

    from work.other_terminations

    group by zero_balance_code;

quit;


/* Retrieve complete first-year performance */

proc sql;

    create table work.termination_history as

    select p.*

    from work.perf_calendar as p

    inner join
    (
        select distinct cohort_year, loan_id
        from work.other_terminations
    ) as t

        on p.loan_id = t.loan_id
        and p.cohort_year = t.cohort_year

    where p.calendar_age between 1 and 12;

quit;


/* Summarize first-year delinquency history */

proc sql;

    create table work.termination_summary as

    select cohort_year,

           loan_id,

           count(distinct calendar_age)
               as observed_months,

           max(serious_delinquency)
               as observed_default,

           sum(missing(serious_delinquency))
               as unknown_status,

           min(case
               when serious_delinquency = 1
               then calendar_age
               else .
           end) as first_default_month

    from work.termination_history

    group by cohort_year, loan_id;

quit;


/* Attach termination history */

proc sql;

    create table work.termination_review as

    select a.loan_id,

           a.cohort_year,

           a.zero_balance_code,

           a.calendar_age as termination_month,

           a.delinquency_status,

           a.current_upb,

           b.observed_months,

           b.observed_default,

           b.unknown_status,

           b.first_default_month

    from work.other_terminations as a

    left join work.termination_summary as b

        on a.loan_id = b.loan_id
        and a.cohort_year = b.cohort_year;

quit;


/* Examine defaults by termination code */

proc freq data=work.termination_review;

    tables zero_balance_code * observed_default
           / missing norow nocol nopercent;

run;


/* Inspect sample terminated loans */

proc print data=work.termination_review(obs=30);

run;
