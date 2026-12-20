
libname credit "&project_dir.";

/* Summarize first-year performance */

proc sql;

    create table work.default_history as

    select cohort_year,
           loan_id,

           count(distinct calendar_age)
               as observed_months,

           count(distinct case
               when serious_delinquency = 0
               then calendar_age
               else .
           end) as known_good_months,

           max(case
               when serious_delinquency = 1
                 or zero_balance_code = '09'
               then 1
               else 0
           end) as default_event,

           min(case
               when serious_delinquency = 1
                 or zero_balance_code = '09'
               then calendar_age
               else .
           end) as first_default_month,

           sum(missing(serious_delinquency))
               as unknown_status

    from work.perf_calendar

    where calendar_age between 1 and 12

    group by cohort_year, loan_id;

quit;


/* Identify other termination events */

proc sql;

    create table work.other_exit_flags as

    select cohort_year,
           loan_id,
           min(calendar_age) as other_exit_month

    from work.other_terminations

    group by cohort_year, loan_id;

quit;


/* Combine origination and outcome information */

proc sql;

    create table work.target_base as

    select o.loan_id,
           o.cohort_year,
           o.first_payment_date,

           h.observed_months,
           h.known_good_months,
           h.default_event,
           h.first_default_month,
           h.unknown_status,

           p.prepaid_validated,
           p.payoff_month,
           p.prepayment_type,

           t.other_exit_month

    from credit.orig_clean as o

    left join work.default_history as h

        on o.loan_id = h.loan_id
        and o.cohort_year = h.cohort_year

    left join work.validated_prepayments as p

        on o.loan_id = p.loan_id
        and o.cohort_year = p.cohort_year

    left join work.other_exit_flags as t

        on o.loan_id = t.loan_id
        and o.cohort_year = t.cohort_year;

quit;


/* Create preliminary default target */

data credit.default_target;

    set work.target_base;

    length outcome_reason $60;

    payment_date = input(first_payment_date,
                         ?? yymmn6.);

    format payment_date yymmn6.;

    default_12m = .;
    eligible_12m = 0;

    /* Require sufficient potential follow-up */

    if missing(payment_date) then
        outcome_reason = "Missing payment date";

    else if payment_date > '01JUL2025'd then
        outcome_reason = "Insufficient calendar follow-up";

    else do;

        eligible_12m = 1;

        /* Observed default takes priority */

        if default_event = 1 then do;

            default_12m = 1;
            outcome_reason = "Observed default";

        end;

        /* Validated voluntary payoff */

        else if prepaid_validated = 1
            and not missing(payoff_month)
            and payoff_month <= 12
            and missing(other_exit_month)
        then do;

            default_12m = 0;
            outcome_reason = "Validated prepayment";

        end;

        /* Twelve known nondefault months */

        else if known_good_months = 12 then do;

            default_12m = 0;
            outcome_reason = "Complete nondefault window";

        end;

        /* Other termination */

        else if not missing(other_exit_month) then
            outcome_reason = "Other termination - unresolved";

        /* Missing or incomplete history */

        else if missing(observed_months) then
            outcome_reason = "No first-year performance";

        else
            outcome_reason = "Incomplete or unknown history";

    end;

run;


/* Examine target distribution */

proc freq data=credit.default_target;

    tables cohort_year * default_12m
           cohort_year * outcome_reason
           cohort_year * eligible_12m
           / missing norow nocol nopercent;

run;


/* Calculate preliminary default rates */

proc sql;

    select cohort_year,

           count(*) as total_loans,

           sum(eligible_12m = 1)
               as eligible_loans,

           sum(default_12m = 1)
               as defaults,

           sum(default_12m = 0)
               as nondefaults,

           sum(missing(default_12m))
               as unclassified,

           mean(default_12m) * 100
               as default_rate format=8.4

    from credit.default_target

    group by cohort_year;

quit;


/* Verify one record per loan */

proc sql;

    select count(*) as total_records,

           count(distinct loan_id)
               as unique_loans,

           count(*) - count(distinct loan_id)
               as duplicate_loans

    from credit.default_target;

quit;
