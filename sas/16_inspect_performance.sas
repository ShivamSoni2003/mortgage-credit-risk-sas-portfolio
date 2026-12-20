
/* Assign permanent library */

libname credit "&project_dir.";

/* Combine performance datasets */

data credit.perf_all;

    set credit.perf2023 (in=a)
        credit.perf2024 (in=b)
        credit.perf2025 (in=c);

    if a then cohort_year = 2023;
    if b then cohort_year = 2024;
    if c then cohort_year = 2025;

run;

/* Examine delinquency and loan termination codes */

proc freq data=credit.perf_all;

    tables cohort_year
           delinquency_status
           zero_balance_code
           / missing;

run;

/* Examine loan age and remaining balance */

proc means data=credit.perf_all
    n nmiss mean std min median max;

    class cohort_year;

    var loan_age
        current_upb
        remaining_months;

run;

/* Check available reporting periods */

proc sql;

    select cohort_year,
           count(*) as total_records,
           count(distinct loan_id) as unique_loans,
           min(reporting_period) as first_period,
           max(reporting_period) as last_period

    from credit.perf_all

    group by cohort_year;

quit;
