
libname credit "&project_dir.";

/* Establish the administrative observation cutoff */

data work.target_cutoff;

    set work.target_review;

    first_payment_sas =
        input(first_payment_date, ?? yymmn6.);

    data_cutoff = '01JUN2026'd;

    format first_payment_sas
           data_cutoff
           horizon_end yymmn6.;

    if not missing(first_payment_sas) then do;

        horizon_end =
            intnx('month', first_payment_sas, 11);

        calendar_eligible =
            (horizon_end <= data_cutoff);

    end;

    else calendar_eligible = .;

run;


/* Summarize calendar eligibility */

proc freq data=work.target_cutoff;

    tables cohort_year*calendar_eligible
           / missing norow nocol nopercent;

run;


/* Examine eligibility and observed defaults */

proc sql;

    select cohort_year,

           count(*) as total_loans,

           sum(calendar_eligible = 1)
               as eligible_loans,

           sum(calendar_eligible = 0)
               as ineligible_loans,

           sum(missing(calendar_eligible))
               as missing_dates,

           sum(calendar_eligible = 1
               and observed_default = 1)
               as eligible_defaults,

           sum(calendar_eligible = 0
               and observed_default = 1)
               as ineligible_defaults

    from work.target_cutoff

    group by cohort_year;

quit;


/* Examine eligibility classifications */

proc freq data=work.target_cutoff;

    tables calendar_eligible*eligibility_status
           / missing norow nocol nopercent;

run;


/* Examine first payment dates in 2025 */

proc freq data=work.target_cutoff;

    where cohort_year = 2025;

    tables first_payment_date*calendar_eligible
           / missing norow nocol nopercent;

run;
