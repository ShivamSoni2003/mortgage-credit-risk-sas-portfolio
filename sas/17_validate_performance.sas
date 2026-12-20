
libname credit "&project_dir.";

/* Check for duplicate monthly records */

proc sql;
    select count(*) as duplicate_groups
    from (
        select cohort_year, loan_id, reporting_period
        from credit.perf_all
        group by cohort_year, loan_id, reporting_period
        having count(*) > 1
    ) as duplicates;
quit;

/* Convert delinquency status into a numeric variable */

data credit.perf_clean;
    set credit.perf_all;

    delinquency_months =
        input(delinquency_status, ?? best32.);

    if not missing(delinquency_months) then
        serious_delinquency = (delinquency_months >= 3);
    else serious_delinquency = .;

run;

/* Validate the conversion */

proc freq data=credit.perf_clean;
    tables delinquency_status * serious_delinquency
        / missing nocol norow nopercent;
run;

/* Summarize available loan history */

proc sql;
    create table credit.loan_history as
    select cohort_year,
           loan_id,
           count(*) as months_observed,
           min(loan_age) as first_loan_age,
           max(loan_age) as max_loan_age,
           min(reporting_period) as first_period,
           max(reporting_period) as last_period
    from credit.perf_clean
    group by cohort_year, loan_id;
quit;

/* Examine available follow-up by cohort */

proc sql;
    select cohort_year,
           count(*) as total_loans,
           sum(max_loan_age >= 12) as reached_age_12,
           sum(max_loan_age < 12) as below_age_12
    from credit.loan_history
    group by cohort_year;
quit;
