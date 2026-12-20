
libname credit "&project_dir.";

/* Attach first payment date to performance records */

proc sql;
    create table work.perf_dates as
    select p.*,
           o.first_payment_date
    from credit.perf_clean as p
    left join credit.orig_clean as o
        on p.loan_id = o.loan_id
        and p.cohort_year = o.cohort_year;
quit;

/* Calculate calendar-based loan age */

data work.perf_calendar;
    set work.perf_dates;

    payment_date =
        input(first_payment_date, ?? yymmn6.);

    report_date =
        input(reporting_period, ?? yymmn6.);

    format payment_date report_date yymmn6.;

    if not missing(payment_date) and
       not missing(report_date) then do;

        calendar_age =
            intck('month', payment_date,
                  report_date) + 1;

        age_difference = calendar_age - loan_age;

    end;
run;

/* Validate calculated dates and ages */

proc sql;
    select cohort_year,
           count(*) as total_records,
           sum(missing(payment_date))
               as missing_payment_dates,
           sum(missing(report_date))
               as missing_reporting_dates,
           sum(missing(calendar_age))
               as missing_calendar_age,
           sum(calendar_age < 0 and
               not missing(calendar_age))
               as negative_calendar_age,
           sum(age_difference ne 0 and
               not missing(age_difference))
               as different_age_records
    from work.perf_calendar
    group by cohort_year;
quit;

/* Examine calendar age distribution */

proc means data=work.perf_calendar
    n nmiss min median max;
    class cohort_year;
    var loan_age calendar_age age_difference;
run;

/* Examine sample records with conflicting loan ages.
   Generalized for the public copy; no fixed loan identifier. */

proc print data=work.perf_calendar(obs=30);
    where not missing(age_difference) and age_difference ne 0;

    var reporting_period
        first_payment_date loan_age
        calendar_age age_difference
        modification_flag delinquency_status;
run;
