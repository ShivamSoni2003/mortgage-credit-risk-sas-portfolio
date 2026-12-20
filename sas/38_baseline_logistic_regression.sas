
libname credit "&project_dir.";


/* Train baseline probability of default model */

title "Baseline Mortgage Default Logistic Regression";

proc logistic data=credit.train_prepared
    outmodel=credit.baseline_model
    plots(only)=roc;

    model default_12m(event='1') =
        credit_score
        dti
        cltv
        original_upb
        interest_rate
        loan_term
        number_of_borrowers
        / clodds=wald;

    units credit_score=10
          dti=5
          cltv=5
          original_upb=50000
          interest_rate=1
          loan_term=12
          number_of_borrowers=1;

    output out=credit.train_baseline_scored
        p=predicted_pd;

run;


/* Examine predicted default probabilities */

title "Distribution of Predicted Default Probabilities";

proc means data=credit.train_baseline_scored
    n nmiss mean std min p25 median p75 p90 p95 p99 max;

    var predicted_pd;

run;


/* Compare predicted probabilities by actual outcome */

title "Predicted PD by Actual Default Status";

proc means data=credit.train_baseline_scored
    n mean median min max;

    class default_12m;

    var predicted_pd;

run;


/* Display sample model predictions */

title "Sample Mortgage Default Predictions";

proc print data=credit.train_baseline_scored(obs=20);

    var loan_id
        credit_score
        dti
        cltv
        default_12m
        predicted_pd;

    format predicted_pd percent10.4;

run;


title;
