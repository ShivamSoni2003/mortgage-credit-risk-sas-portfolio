libname credit "&project_dir.";


/* Document final model selection */

data credit.model_selection;

    length model $25
           model_role $15
           selection_reason $300;

    format selection_date date9.;

    selection_date = today();

    training_year = 2023;
    validation_year = 2024;
    testing_year = 2025;


    /* Baseline model */

    model = "Baseline";

    model_role = "Challenger";

    selection_reason =
        "Simpler logistic regression model.
         Better overall portfolio calibration.
         Also serves as the fallback model.";

    output;


    /* Enhanced model */

    model = "Enhanced_Fallback";

    model_role = "Champion";

    selection_reason =
        "Selected based on validation ROC-AUC,
         average precision, Brier score,
         log loss and top-decile lift.
         Uses baseline predictions when
         enhanced predictions are unavailable.";

    output;

run;


/* Display final model selection */

title "Final Credit Risk Model Selection";

proc print data=credit.model_selection noobs;
run;


/* Verify saved model datasets */

title "Permanent Logistic Regression Models";

proc sql;

    select memname,
           nobs,
           nvar

    from dictionary.tables

    where libname = 'CREDIT'

      and memname in
          ('BASELINE_MODEL',
           'ENHANCED_MODEL',
           'MODEL_SELECTION');

quit;


/* Verify validation gains and lift */

title "Final Validation Lift Comparison";

proc print data=credit.validation_gains_lift
    noobs;

    where risk_decile in (10,9,8,6);

    var model
        population_pct
        cumulative_defaults
        cumulative_gain
        cumulative_lift;

    format population_pct
           cumulative_gain percent12.4;

run;

title;