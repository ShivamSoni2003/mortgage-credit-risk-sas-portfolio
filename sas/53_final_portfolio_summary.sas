libname credit "&project_dir.";


/* Summarize the modeling population */

title "Final Modeling Population";

proc sql;

    create table credit.final_population_summary as

    select cohort_year,

           count(*) as total_loans,

           sum(default_12m) as total_defaults,

           sum(default_12m=0) as total_nondefaults,

           mean(default_12m) as default_rate
               format=percent12.4

    from credit.modeling_data

    group by cohort_year

    order by cohort_year;

quit;

proc print data=credit.final_population_summary noobs;
run;


/* Overall modeling portfolio */

title "Overall Modeling Portfolio";

proc sql;

    select count(*) as total_loans,

           sum(default_12m) as total_defaults,

           sum(default_12m=0) as total_nondefaults,

           mean(default_12m) as default_rate
               format=percent12.4

    from credit.modeling_data;

quit;


/* Display selected model */

title "Final Champion and Challenger Models";

proc print data=credit.model_selection noobs;
run;


/* Final test classification results */

title "Final Out-of-Sample Classification Performance";

proc print data=credit.test_classification_metrics noobs;

    var model threshold tp fp tn fn
        precision recall f1_score
        balanced_accuracy;

run;


/* Calculate final portfolio calibration */

title "Final Test Portfolio Calibration";

proc sql;

    create table credit.final_portfolio_calibration as

    select count(*) as total_loans,

           sum(default_12m) as actual_defaults,

           sum(final_pd) as expected_defaults
               format=12.4,

           mean(default_12m) as actual_default_rate
               format=percent12.4,

           mean(final_pd) as predicted_default_rate
               format=percent12.4,

           sum(default_12m)/sum(final_pd)
               as observed_expected_ratio
               format=12.4,

           mean((default_12m-final_pd)**2)
               as brier_score
               format=12.8

    from credit.test_final_scored;

quit;

proc print data=credit.final_portfolio_calibration noobs;
run;


/* Save key risk-ranking results */

data credit.final_risk_summary;

    set credit.test_gains_lift;

    where risk_decile in (10,9,8,7,6);

    keep risk_decile
         cumulative_loans
         cumulative_defaults
         population_pct
         cumulative_gain
         cumulative_lift;

    format population_pct
           cumulative_gain percent12.4;

run;


title "Final Business Risk Ranking Results";

proc print data=credit.final_risk_summary noobs;
run;


/* Inventory of permanent project datasets */

title "Permanent Project Dataset Inventory";

proc sql;

    select memname as dataset_name,

           nobs as observations,

           nvar as variables

    from dictionary.tables

    where libname="CREDIT"
      and memtype="DATA"

    order by memname;

quit;

title;
