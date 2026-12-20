
libname credit "&project_dir.";


/* Prepare validation categorical predictors */

data credit.validation_enhanced;

    set credit.validation_prepared;

    length eligibility_group $8;

    if missing(special_eligibility) then
        eligibility_group = "BLANK";

    else if special_eligibility in ('F','H') then
        eligibility_group = special_eligibility;

    else eligibility_group = "OTHER";

run;


/* Check validation eligibility categories */

title "Validation Eligibility Categories";

proc freq data=credit.validation_enhanced;

    tables eligibility_group / missing;

run;


/* Score validation data using baseline model */

proc logistic inmodel=credit.baseline_model;

    score data=credit.validation_enhanced
        out=credit.validation_baseline_scored;

run;


/* Score validation data using enhanced model */

proc logistic inmodel=credit.enhanced_model;

    score data=credit.validation_enhanced
        out=credit.validation_enhanced_scored;

run;


/* Combine predictions from both models */

proc sql;

    create table credit.validation_comparison as

    select a.loan_id,
           a.default_12m,
           a.P_1 as baseline_pd,
           b.P_1 as enhanced_pd

    from credit.validation_baseline_scored as a

    left join credit.validation_enhanced_scored as b

        on a.loan_id = b.loan_id;

quit;


/* Validate scoring results */

title "Validation Scoring Summary";

proc sql;

    select count(*) as total_loans,
           count(distinct loan_id) as unique_loans,
           sum(default_12m = 1) as defaults,
           sum(default_12m = 0) as nondefaults,
           sum(missing(baseline_pd)) as missing_baseline,
           sum(missing(enhanced_pd)) as missing_enhanced

    from credit.validation_comparison;

quit;


/* Examine predicted probabilities */

title "Validation Predicted Default Probabilities";

proc means data=credit.validation_comparison
    n nmiss mean std min median p90 p95 p99 max;

    var baseline_pd enhanced_pd;

run;


/* Compare predictions by actual outcome */

title "Validation Predictions by Actual Default Status";

proc means data=credit.validation_comparison
    n mean median min max;

    class default_12m;

    var baseline_pd enhanced_pd;

run;


/* Display sample predictions */

title "Sample Validation Predictions";

proc print data=credit.validation_comparison(obs=20);

    format baseline_pd enhanced_pd percent10.4;

run;


title;
