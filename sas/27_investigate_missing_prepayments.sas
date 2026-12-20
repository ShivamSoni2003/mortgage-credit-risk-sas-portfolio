
libname credit "&project_dir.";

/* Identify the 190 missing loans */

proc sql;

    create table work.missing_prepayments as

    select a.*

    from work.prepayment_review as a

    left join work.payoff_validation as b
        on a.loan_id = b.loan_id
        and a.cohort_year = b.cohort_year

    where missing(b.loan_id);

quit;


/* Count missing loans by cohort */

proc freq data=work.missing_prepayments;

    tables cohort_year / missing;

run;


/* Retrieve their complete performance history */

proc sql;

    create table work.missing_prepay_history as

    select a.loan_id,
           a.cohort_year,
           a.first_payment_sas,
           b.reporting_period,
           b.loan_age,
           b.delinquency_status,
           b.serious_delinquency,
           b.zero_balance_code,
           b.current_upb

    from work.missing_prepayments as a

    left join credit.perf_clean as b
        on a.loan_id = b.loan_id
        and a.cohort_year = b.cohort_year;

quit;


/* Calculate observation months without filtering */

data work.missing_prepay_history;

    set work.missing_prepay_history;

    reporting_sas =
        input(reporting_period, ?? yymmn6.);

    format first_payment_sas
           reporting_sas yymmn6.;

    if not missing(reporting_sas)
       and not missing(first_payment_sas) then

        observation_month =
            intck('month',
                  first_payment_sas,
                  reporting_sas) + 1;

run;


/* Examine reporting months and termination codes */

proc freq data=work.missing_prepay_history;

    tables observation_month
           zero_balance_code
           delinquency_status / missing;

    tables observation_month*zero_balance_code
           / missing norow nocol nopercent;

run;


/* Summarize each missing loan */

proc sql;

    create table work.missing_prepay_summary as

    select cohort_year,
           loan_id,

           count(reporting_period)
               as total_records,

           min(observation_month)
               as first_month,

           max(observation_month)
               as last_month,

           min(case
               when zero_balance_code = '01'
               then observation_month
               else .
               end) as payoff_month,

           sum(serious_delinquency = 1)
               as serious_events,

           max(case
               when zero_balance_code = '01'
                and current_upb = 0
               then 1
               else 0
               end) as confirmed_payoff

    from work.missing_prepay_history

    group by cohort_year, loan_id;

quit;


/* Examine loan-level results */

proc freq data=work.missing_prepay_summary;

    tables payoff_month
           confirmed_payoff
           serious_events / missing;

run;


/* Inspect sample records */

proc print data=work.missing_prepay_summary(obs=30);
run;

proc print data=work.missing_prepay_history(obs=30);
run;
