
libname credit "&project_dir.";

/* Calculate maximum observed age for each loan */

proc sql;
    create table work.age_summary as
    select cohort_year,
           loan_id,
           min(loan_age) as min_age,
           max(loan_age) as max_age,
           max(reporting_period) as last_period,
           sum(missing(loan_age)) as missing_ages
    from credit.perf_clean
    group by cohort_year, loan_id;
quit;

/* Compare maximum age with final reported age */

proc sql;
    create table work.age_validation as
    select a.*,
           p.loan_age as final_age
    from work.age_summary as a
    inner join credit.perf_clean as p
        on a.loan_id = p.loan_id
        and a.cohort_year = p.cohort_year
        and a.last_period = p.reporting_period;
quit;

/* Identify potential loan age problems */

data work.age_validation;
    set work.age_validation;

    age_decreased = 0;

    if not missing(final_age) and
       not missing(max_age) then do;
        if final_age < max_age then
            age_decreased = 1;
    end;

    missing_final_age = missing(final_age);

    age_conflict = 0;

    if max_age >= 12 and final_age < 12 then
        age_conflict = 1;
run;

/* Summarize inconsistencies by cohort */

proc sql;
    select cohort_year,
           count(*) as total_loans,
           sum(age_decreased) as decreased_age,
           sum(missing_final_age) as missing_final,
           sum(age_conflict) as conflicting_loans
    from work.age_validation
    group by cohort_year;
quit;

/* Inspect conflicting records */

proc print data=work.age_validation
    (obs=20);
    where age_conflict = 1;
run;
