/* STEP 41: Investigate unseen categorical levels

   Reconstructed from the original Program 41 SAS results.
   Run after Program 40, with the CREDIT library assigned.
   This diagnostic does not change fitted models or predictions.
*/

/* Check the number of missing predictions */
libname credit "&project_dir.";
title "Missing Validation Predictions";

proc sql;
    select count(*) as total_loans,
           sum(missing(enhanced_pd)) as missing_enhanced,
           sum(missing(baseline_pd)) as missing_baseline
    from credit.validation_comparison;
quit;


/* Compare categorical distributions */

title "Training Categorical Distributions";

proc freq data=credit.train_enhanced;
    tables eligibility_group occupancy_status loan_purpose
           property_type first_time_homebuyer channel / missing;
run;

title "Validation Categorical Distributions";

proc freq data=credit.validation_enhanced;
    tables eligibility_group occupancy_status loan_purpose
           property_type first_time_homebuyer channel / missing;
run;


/* Examine the eligibility groups of unscored validation loans */

title "Missing Enhanced Predictions by Eligibility Group";

proc sql;
    select special_eligibility,
           eligibility_group,
           count(*) as affected_loans
    from credit.validation_enhanced_scored
    where missing(P_1)
    group by special_eligibility, eligibility_group;
quit;


/* Identify eligibility groups not observed in training */

title "Unseen Eligibility Groups in Validation";

proc sql;
    select v.eligibility_group,
           count(*) as validation_loans,
           sum(missing(v.P_1)) as missing_enhanced
    from credit.validation_enhanced_scored as v
    where not exists (
        select 1
        from credit.train_enhanced as t
        where t.eligibility_group = v.eligibility_group
    )
    group by v.eligibility_group;
quit;


/* Compare original and grouped eligibility categories */

title "Training and Validation Eligibility Comparison";

proc sql;
    select "Training" as dataset length=10,
           special_eligibility,
           eligibility_group,
           count(*) as total_loans,
           sum(default_12m=1) as defaults
    from credit.train_enhanced
    group by special_eligibility, eligibility_group

    union all

    select "Validation" as dataset length=10,
           special_eligibility,
           eligibility_group,
           count(*) as total_loans,
           sum(default_12m=1) as defaults
    from credit.validation_enhanced
    group by special_eligibility, eligibility_group;
quit;

title;

