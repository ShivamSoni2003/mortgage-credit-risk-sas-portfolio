
libname credit "&project_dir.";

/* Check for inconsistent target assignments */

proc sql;

    select count(*) as total_loans,

           count(distinct loan_id)
               as unique_loans,

           sum(missing(loan_id))
               as missing_loan_ids,

           sum(eligible_12m = 0
               and not missing(default_12m))
               as ineligible_classified,

           sum(default_12m = 0
               and default_event = 1)
               as missed_defaults,

           sum(default_12m = 1
               and default_event ne 1)
               as unsupported_defaults,

           sum(default_12m = 0
               and not missing(other_exit_month))
               as unresolved_nondefaults,

           sum(default_12m = 0
               and unknown_status > 0)
               as unknown_nondefaults

    from credit.default_target;

quit;


/* Examine special delinquency statuses */

proc freq data=work.perf_calendar;

    where calendar_age between 1 and 12
          and missing(serious_delinquency);

    tables delinquency_status * zero_balance_code
           / missing norow nocol nopercent;

run;


/* Review pre-first-payment payoffs */

proc sql;

    select cohort_year,

           count(*) as early_payoff_loans,

           sum(default_12m = 0)
               as classified_nondefaults

    from credit.default_target

    where prepaid_validated = 1
          and not missing(payoff_month)
          and payoff_month <= 0

    group by cohort_year;

quit;


/* Calculate default rates and sample retention */

proc sql;

    select cohort_year,

           count(*) as original_loans,

           sum(eligible_12m = 1)
               as calendar_eligible,

           count(default_12m)
               as classified_loans,

           sum(default_12m = 1)
               as defaults,

           sum(default_12m = 0)
               as nondefaults,

           count(default_12m) / count(*) * 100
               as retention_rate format=8.2,

           mean(default_12m) * 100
               as default_rate format=8.4

    from credit.default_target

    group by cohort_year;

quit;


/* Examine timing of observed defaults */

proc freq data=credit.default_target;

    where default_12m = 1;

    tables cohort_year * first_default_month
           / missing norow nocol nopercent;

run;


/* Overall target distribution */

proc freq data=credit.default_target;

    tables default_12m outcome_reason / missing;

run;
