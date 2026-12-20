libname credit "&project_dir.";


/* Identify special events during the first 12 months */

proc sql;

    create table work.special_event_history as

    select p.loan_id,
           p.cohort_year,
           p.reporting_period,
           p.delinquency_status,
           p.zero_balance_code,
           p.current_upb,
           t.eligible_12m,
           t.default_12m_final,
           t.final_outcome_reason,

           intck('month',
                 t.payment_date,
                 input(p.reporting_period, yymmn6.))
                 + 1 as observation_month

    from credit.perf_clean as p

    inner join credit.default_target_final as t

        on p.loan_id = t.loan_id
        and p.cohort_year = t.cohort_year

    where not missing(t.payment_date)

      and calculated observation_month between 1 and 12

      and (
          p.delinquency_status in ('RA','XX')
          or
          p.zero_balance_code in ('02','03','09',
                                  '15','16','96')
      );

quit;


/* Review special delinquency codes */

title "Special Delinquency Status Audit";

proc sql;

    select delinquency_status,
           eligible_12m,
           default_12m_final,
           count(*) as monthly_records,
           count(distinct loan_id) as unique_loans

    from work.special_event_history

    where delinquency_status in ('RA','XX')

    group by delinquency_status,
             eligible_12m,
             default_12m_final;

quit;


/* Review termination codes */

title "Special Loan Termination Audit";

proc sql;

    select zero_balance_code,
           eligible_12m,
           default_12m_final,
           count(distinct loan_id) as unique_loans

    from work.special_event_history

    where not missing(zero_balance_code)

    group by zero_balance_code,
             eligible_12m,
             default_12m_final;

quit;


/* Identify potential unrecognized credit events */

proc sql;

    create table work.potential_missed_defaults as

    select distinct loan_id,
           cohort_year,
           default_12m_final,
           final_outcome_reason

    from work.special_event_history

    where eligible_12m = 1

      and (
          delinquency_status = 'RA'
          or
          zero_balance_code in ('03','09')
      )

      and default_12m_final ne 1;

quit;


/* Count potential missed defaults */

title "Potential Missed Default Events";

proc sql;

    select count(*) as potential_missed_defaults

    from work.potential_missed_defaults;

quit;


/* Display affected loans */

proc print data=work.potential_missed_defaults
    noobs;
run;


/* Confirm existing target population */

title "Final Target Population Verification";

proc sql;

    select count(*) as total_loans,
           sum(default_12m_final=1) as defaults,
           sum(default_12m_final=0) as nondefaults,
           sum(missing(default_12m_final))
               as unclassified

    from credit.default_target_final;

quit;

title;