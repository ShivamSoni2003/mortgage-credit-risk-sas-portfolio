libname credit "&project_dir.";


/* Prepare categorical variables */

data credit.test_enhanced;

    set credit.test_prepared;

    length eligibility_group $8;

    if missing(special_eligibility) then
        eligibility_group = "BLANK";

    else if special_eligibility in ('F','H') then
        eligibility_group = special_eligibility;

    else
        eligibility_group = "OTHER";

run;


/* Review categorical distribution */

title "Test Dataset Eligibility Groups";

proc freq data=credit.test_enhanced;

    tables eligibility_group / missing;

run;


/* Score using the baseline model */

title "Baseline Model Test Scoring";

proc logistic inmodel=credit.baseline_model;

    score data=credit.test_enhanced
          out=credit.test_baseline_scored;

run;


/* Score using the enhanced model */

title "Enhanced Model Test Scoring";

proc logistic inmodel=credit.enhanced_model;

    score data=credit.test_enhanced
          out=credit.test_enhanced_scored;

run;


/* Combine model predictions */

proc sql;

    create table credit.test_comparison as

    select a.loan_id,
           a.default_12m,
           a.P_1 as baseline_pd,
           b.P_1 as enhanced_pd

    from credit.test_baseline_scored as a

    left join credit.test_enhanced_scored as b

        on a.loan_id = b.loan_id;

quit;


/* Apply the established fallback strategy */

data credit.test_final_scored;

    set credit.test_comparison;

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

    label final_pd =
        "Final Predicted Default Probability";

run;


/* Verify scoring coverage */

title "Final Test Scoring Summary";

proc sql;

    select count(*) as total_loans,

           count(distinct loan_id)
               as unique_loans,

           sum(default_12m=1)
               as defaults,

           sum(default_12m=0)
               as nondefaults,

           sum(missing(baseline_pd))
               as missing_baseline,

           sum(missing(enhanced_pd))
               as missing_enhanced,

           sum(fallback_flag=0)
               as enhanced_scores,

           sum(fallback_flag=1)
               as fallback_scores,

           sum(missing(final_pd))
               as missing_predictions,

           sum(not missing(final_pd) and
               (final_pd < 0 or final_pd > 1))
               as invalid_predictions,

           mean(not missing(final_pd))*100
               as scoring_coverage format=8.4

    from credit.test_final_scored;

quit;


/* Review scoring sources */

title "Test Scoring Source Distribution";

proc freq data=credit.test_final_scored;

    tables scoring_source
           scoring_source*default_12m / missing;

run;


/* Review predicted probabilities */

title "Test Predicted Probability Distribution";

proc means data=credit.test_final_scored
    n nmiss mean std min median p90 p95 p99 max;

    var baseline_pd enhanced_pd final_pd;

run;


/* Compare predictions by actual outcome */

title "Test Predictions by Actual Default Status";

proc means data=credit.test_final_scored
    n mean median min max;

    class default_12m;

    var baseline_pd final_pd;

run;


/* Review fallback loans */

title "Test Loans Using Baseline Fallback";

proc print data=credit.test_final_scored(obs=20);

    where fallback_flag=1;

    var loan_id
        default_12m
        baseline_pd
        enhanced_pd
        final_pd
        scoring_source;

    format baseline_pd enhanced_pd
           final_pd percent10.4;

run;

title;