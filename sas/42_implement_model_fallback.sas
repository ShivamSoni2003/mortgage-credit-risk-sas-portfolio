libname credit "&project_dir.";


/* Implement baseline fallback strategy */

data credit.validation_final_scored;

    set credit.validation_comparison;

    length scoring_source $10;

    if not missing(enhanced_pd) then do;

        final_pd = enhanced_pd;
        fallback_flag = 0;
        scoring_source = "Enhanced";

    end;

    else if not missing(baseline_pd) then do;

        final_pd = baseline_pd;
        fallback_flag = 1;
        scoring_source = "Baseline";

    end;

    else do;

        final_pd = .;
        fallback_flag = .;
        scoring_source = "Unscored";

    end;

    label final_pd = "Final Predicted Default Probability";

run;


/* Verify scoring coverage */

title "Final Validation Scoring Summary";

proc sql;

    select count(*) as total_loans,
           count(distinct loan_id) as unique_loans,
           sum(default_12m = 1) as defaults,
           sum(default_12m = 0) as nondefaults,
           sum(fallback_flag = 0) as enhanced_scores,
           sum(fallback_flag = 1) as fallback_scores,
           sum(missing(final_pd)) as missing_predictions,
           sum(not missing(final_pd) and
               (final_pd < 0 or final_pd > 1))
               as invalid_predictions,
           mean(not missing(final_pd))*100
               as scoring_coverage format=8.4

    from credit.validation_final_scored;

quit;


/* Examine scoring sources */

title "Scoring Source Distribution";

proc freq data=credit.validation_final_scored;

    tables scoring_source
           scoring_source*default_12m / missing;

run;


/* Examine fallback predictions */

title "Loans Using Baseline Fallback";

proc print data=credit.validation_final_scored;

    where fallback_flag = 1;

    var loan_id
        default_12m
        baseline_pd
        enhanced_pd
        final_pd
        scoring_source;

    format baseline_pd enhanced_pd final_pd percent10.4;

run;


/* Compare predicted probabilities */

title "Final Validation Probability Comparison";

proc means data=credit.validation_final_scored
    n nmiss mean std min median p90 p95 p99 max;

    var baseline_pd enhanced_pd final_pd;

run;


/* Compare predictions by actual outcome */

title "Final Predictions by Actual Default Status";

proc means data=credit.validation_final_scored
    n mean median min max;

    class default_12m;

    var baseline_pd final_pd;

run;


title;