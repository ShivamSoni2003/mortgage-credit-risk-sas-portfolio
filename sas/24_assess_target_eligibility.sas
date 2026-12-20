
libname credit "&project_dir.";

/* Combine observation coverage and loan events */

proc sql;

    create table work.target_review as

    select o.loan_id,
           o.cohort_year,
           o.first_payment_date,

           w.observed_months,
           w.complete_window,

           e.observed_default,
           e.first_default_month,
           e.unknown_status,
           e.prepaid,
           e.repurchased

    from credit.orig_clean as o

    left join work.window_summary as w
        on o.loan_id = w.loan_id
        and o.cohort_year = w.cohort_year

    left join work.loan_events as e
        on o.loan_id = e.loan_id
        and o.cohort_year = e.cohort_year;

quit;


/* Categorize loans for target eligibility review */

data work.target_review;

    set work.target_review;

    length eligibility_status $40;

    if missing(observed_default) then
        eligibility_status = "No performance history";

    else if observed_default = 1 then
        eligibility_status = "Observed default";

    else if unknown_status = 1 then
        eligibility_status = "Unknown delinquency status";

    else if repurchased = 1 then
        eligibility_status = "Repurchased - review";

    else if complete_window = 1 then
        eligibility_status = "Complete window - no default";

    else if prepaid = 1 then
        eligibility_status = "Early prepayment - review";

    else
        eligibility_status = "Incomplete observation";

run;


/* Summarize eligibility by cohort */

proc freq data=work.target_review;

    tables cohort_year*eligibility_status
           / norow nocol nopercent;

run;


/* Check dataset integrity */

proc sql;

    select count(*) as total_records,
           count(distinct loan_id) as unique_loans,
           sum(observed_default = 1)
               as observed_defaults,
           sum(missing(observed_default))
               as missing_performance

    from work.target_review;

quit;


/* Examine overlap between loan events */

proc freq data=work.target_review;

    tables observed_default*complete_window
           observed_default*prepaid
           observed_default*repurchased
           / missing norow nocol nopercent;

run;
