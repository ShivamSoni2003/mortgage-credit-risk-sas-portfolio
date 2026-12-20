
libname credit "&project_dir.";

/* Identify validated regular prepayments */

data work.regular_prepaid;

    set work.payoff_validation;

    where payoff_status = "Validated prepayment";

    length prepayment_type $40;

    prepayment_type = "Regular prepayment";

    prepaid_validated = 1;

    keep cohort_year loan_id payoff_month
         prepayment_type prepaid_validated;

run;


/* Identify pre-first-payment payoffs */

data work.before_first_payment;

    set work.missing_prepay_summary;

    where confirmed_payoff = 1
      and serious_events = 0
      and not missing(payoff_month)
      and payoff_month <= 0
      and total_records = 1;

    length prepayment_type $40;

    prepayment_type = "Before first payment";

    prepaid_validated = 1;

    keep cohort_year loan_id payoff_month
         prepayment_type prepaid_validated;

run;


/* Combine both prepayment populations */

data work.validated_prepayments;

    set work.regular_prepaid
        work.before_first_payment;

run;


/* Summarize validated prepayments */

proc freq data=work.validated_prepayments;

    tables cohort_year * prepayment_type
           / missing norow nocol nopercent;

run;


/* Check for duplicate loan identifiers */

proc sql;

    select count(*) as total_records,

           count(distinct loan_id)
               as unique_loans,

           count(*) - count(distinct loan_id)
               as duplicate_loans

    from work.validated_prepayments;

quit;


/* Reconcile original prepayment population */

proc sql;

    create table work.prepayment_reconciled as

    select a.*,

           b.payoff_month as validated_payoff_month,

           b.prepayment_type,

           case
               when b.prepaid_validated = 1
               then 1
               else 0
           end as prepaid_validated

    from work.prepayment_review as a

    left join work.validated_prepayments as b

        on a.loan_id = b.loan_id

        and a.cohort_year = b.cohort_year;

quit;


/* Verify final reconciliation */

proc freq data=work.prepayment_reconciled;

    tables cohort_year * prepaid_validated
           / missing norow nocol nopercent;

run;


/* Inspect unresolved prepayments */

proc print data=work.prepayment_reconciled(obs=20);

    where prepaid_validated = 0;

run;
