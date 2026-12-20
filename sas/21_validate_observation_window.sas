
libname credit "&project_dir.";

/* Inspect negative calendar ages */

proc print data=work.perf_calendar;
    where calendar_age < 0
          and not missing(calendar_age);

    var loan_id cohort_year
        first_payment_date reporting_period
        loan_age calendar_age
        delinquency_status zero_balance_code;
run;


/* Calculate observation coverage for each loan */

proc sql;
    create table work.window_summary as
    select cohort_year,
           loan_id,

           min(calendar_age) as min_age,

           max(calendar_age) as max_age,

           count(distinct case
               when calendar_age between 1 and 12
               then calendar_age
               else .
           end) as observed_months,

           sum(case
               when calendar_age between 1 and 12
               then 1
               else 0
           end) as window_records

    from work.perf_calendar
    group by cohort_year, loan_id;
quit;


/* Identify incomplete observation windows */

data work.window_summary;
    set work.window_summary;

    complete_window = (observed_months = 12);

    reached_month12 = (max_age >= 12);

    missing_months = 12 - observed_months;

    gap_flag = (reached_month12 = 1
                and observed_months < 12);

    duplicate_month_flag =
        (window_records > observed_months);
run;


/* Summarize observation coverage by cohort */

proc sql;
    select cohort_year,

           count(*) as total_loans,

           sum(complete_window)
               as complete_12_months,

           sum(1 - complete_window)
               as incomplete_windows,

           sum(reached_month12)
               as reached_month12,

           sum(gap_flag)
               as loans_with_gaps,

           sum(duplicate_month_flag)
               as duplicate_month_loans,

           mean(complete_window)*100
               as pct_complete format=8.2

    from work.window_summary
    group by cohort_year;
quit;


/* Examine distribution of observed months */

proc freq data=work.window_summary;
    tables cohort_year*observed_months
           / norow nocol nopercent;
run;
