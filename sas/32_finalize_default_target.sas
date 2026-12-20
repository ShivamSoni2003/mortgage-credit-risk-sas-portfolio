
libname credit "&project_dir.";


/* Finalize the default target */

data credit.default_target_final;

    set credit.default_target;

    length final_outcome_reason $60;

    default_12m_final = default_12m;

    final_outcome_reason = outcome_reason;

    correction_flag = 0;


    /* Remove unresolved nondefault classifications */

    if default_12m = 0
       and not missing(other_exit_month)
    then do;

        default_12m_final = .;

        final_outcome_reason =
            "Other termination - unresolved";

        correction_flag = 1;

    end;

    label default_12m_final =
        "12-Month Mortgage Default Indicator";

run;


/* Verify number of corrected loans */

proc freq data=credit.default_target_final;

    tables correction_flag / missing;

run;


/* Validate finalized target */

proc sql;

    select count(*) as total_loans,

           count(distinct loan_id)
               as unique_loans,

           sum(default_12m_final = 0
               and not missing(other_exit_month))
               as unresolved_nondefaults,

           sum(default_12m_final = 0
               and default_event = 1)
               as missed_defaults,

           sum(default_12m_final = 1
               and default_event ne 1)
               as unsupported_defaults,

           sum(eligible_12m = 0
               and not missing(default_12m_final))
               as ineligible_classified,

           sum(default_12m_final = 0
               and unknown_status > 0)
               as unknown_nondefaults

    from credit.default_target_final;

quit;


/* Final default rates by cohort */

proc sql;

    select cohort_year,

           count(*) as total_loans,

           count(default_12m_final)
               as classified_loans,

           sum(default_12m_final = 1)
               as defaults,

           sum(default_12m_final = 0)
               as nondefaults,

           sum(missing(default_12m_final))
               as unclassified,

           mean(default_12m_final) * 100
               as default_rate format=8.4

    from credit.default_target_final

    group by cohort_year;

quit;


/* Overall final target distribution */

proc freq data=credit.default_target_final;

    tables default_12m_final
           final_outcome_reason / missing;

run;


/* Review corrected loans */

proc print data=credit.default_target_final;

    where correction_flag = 1;

    var loan_id cohort_year
        default_12m default_12m_final
        other_exit_month final_outcome_reason;

run;
