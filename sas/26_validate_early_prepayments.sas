
libname credit "&project_dir.";

/* Identify eligible early prepaid loans */

data work.prepayment_review;

    set work.target_cutoff;

    where calendar_eligible = 1
      and eligibility_status =
          "Early prepayment - review";

run;


/* Retrieve monthly performance records */

proc sql;

    create table work.prepayment_history as

    select a.loan_id,
           a.cohort_year,
           a.first_payment_sas,
           b.reporting_period,
           b.delinquency_status,
           b.serious_delinquency,
           b.zero_balance_code,
           b.current_upb

    from work.prepayment_review as a

    inner join credit.perf_clean as b
        on a.loan_id = b.loan_id
        and a.cohort_year = b.cohort_year;

quit;


/* Calculate calendar observation months */

data work.prepayment_history;

    set work.prepayment_history;

    reporting_sas =
        input(reporting_period, ?? yymmn6.);

    if not missing(reporting_sas);

    observation_month =
        intck('month',
              first_payment_sas,
              reporting_sas) + 1;

    if observation_month >= 1
       and observation_month <= 12;

run;


/* Identify the first reported payoff */

proc sql;

    create table work.payoff_summary as

    select cohort_year,
           loan_id,

           min(case
               when zero_balance_code = '01'
               then observation_month
               else .
               end) as payoff_month

    from work.prepayment_history

    group by cohort_year, loan_id;

quit;


/* Validate payment history through payoff */

proc sql;

    create table work.payoff_validation as

    select a.cohort_year,
           a.loan_id,
           a.payoff_month,

           count(distinct b.observation_month)
               as months_observed,

           sum(b.serious_delinquency = 1)
               as serious_events,

           sum(case
               when b.observation_month
                    is not missing
                and b.serious_delinquency
                    is missing
               then 1
               else 0
               end) as unknown_months,

           max(case
               when b.observation_month =
                    a.payoff_month
                and b.zero_balance_code = '01'
                and b.current_upb = 0
               then 1
               else 0
               end) as zero_balance_confirmed

    from work.payoff_summary as a

    left join work.prepayment_history as b
        on a.loan_id = b.loan_id
        and a.cohort_year = b.cohort_year
        and b.observation_month <= a.payoff_month

    group by a.cohort_year,
             a.loan_id,
             a.payoff_month;

quit;


/* Categorize early prepayments */

data work.payoff_validation;

    set work.payoff_validation;

    length payoff_status $40;

    if missing(payoff_month) then
        payoff_status = "Missing payoff month";

    else if serious_events > 0 then
        payoff_status = "Serious delinquency";

    else if unknown_months > 0 then
        payoff_status = "Unknown payment status";

    else if months_observed ne payoff_month then
        payoff_status = "Incomplete payment history";

    else if zero_balance_confirmed ne 1 then
        payoff_status = "Unconfirmed zero balance";

    else
        payoff_status = "Validated prepayment";

run;


/* Summarize results */

proc freq data=work.payoff_validation;

    tables cohort_year*payoff_status
           / missing norow nocol nopercent;

    tables payoff_month / missing;

run;


/* Check loan counts */

proc sql;

    select count(*) as total_reviewed,

           sum(payoff_status =
               "Validated prepayment")
               as validated_prepaid

    from work.payoff_validation;

quit;


/* Inspect sample records */

proc print data=work.payoff_validation(obs=20);
run;
