libname credit "&project_dir.";


/* Create reusable model evaluation macro */

%macro evaluate_test(score=, model=, suffix=);


/* Calculate population and calibration statistics */

proc sql noprint;

    create table work.summary_&suffix as

    select count(*) as total_loans,

           sum(default_12m=1) as defaults,

           sum(default_12m=0) as nondefaults,

           mean(default_12m) as actual_rate,

           mean(&score) as predicted_rate,

           sum(&score) as expected_defaults,

           mean((default_12m-&score)**2)
               as brier_score

    from credit.test_final_scored

    where not missing(&score)
      and default_12m in (0,1);

quit;


/* Group identical predicted probabilities */

proc sql;

    create table work.groups_&suffix as

    select &score as threshold,

           sum(default_12m=1) as events,

           sum(default_12m=0) as nonevents

    from credit.test_final_scored

    where not missing(&score)
      and default_12m in (0,1)

    group by &score

    order by threshold desc;

quit;


/* Calculate ROC, KS and average precision */

data work.metrics_&suffix
     credit.test_curve_&suffix;

    if _n_=1 then
        set work.summary_&suffix;

    set work.groups_&suffix end=last;

    length model $40;

    model="&model";

    retain cumulative_events 0
           cumulative_nonevents 0
           previous_tpr 0
           previous_fpr 0
           roc_auc 0
           ks_statistic 0
           average_precision 0;

    cumulative_events + events;

    cumulative_nonevents + nonevents;

    tpr = cumulative_events/defaults;

    fpr = cumulative_nonevents/nondefaults;

    recall = tpr;

    precision = cumulative_events /
        (cumulative_events+cumulative_nonevents);


    /* Trapezoidal ROC-AUC */

    roc_auc + (fpr-previous_fpr) *
        (tpr+previous_tpr)/2;


    /* Maximum separation */

    ks_statistic = max(
        ks_statistic,
        abs(tpr-fpr)
    );


    /* Average precision */

    average_precision +
        precision*(tpr-previous_tpr);


    previous_tpr = tpr;

    previous_fpr = fpr;


    output credit.test_curve_&suffix;


    /* Save final performance metrics */

    if last then do;

        gini = 2*roc_auc-1;

        observed_expected_ratio =
            defaults/expected_defaults;

        ap_lift =
            average_precision/actual_rate;

        output work.metrics_&suffix;

    end;

run;

%mend;


/* Evaluate baseline model */

%evaluate_test(
    score=baseline_pd,
    model=Baseline Logistic,
    suffix=baseline
);


/* Evaluate enhanced model with fallback */

%evaluate_test(
    score=final_pd,
    model=Enhanced with Fallback,
    suffix=enhanced
);


/* Combine final model performance metrics */

data credit.test_performance_metrics;

    set work.metrics_baseline
        work.metrics_enhanced;

    keep model
         total_loans
         defaults
         nondefaults
         roc_auc
         gini
         ks_statistic
         average_precision
         ap_lift
         brier_score
         actual_rate
         predicted_rate
         expected_defaults
         observed_expected_ratio;

run;


/* Display discrimination results */

title "Out-of-Sample Discrimination Metrics";

proc print data=credit.test_performance_metrics
    noobs;

    var model
        total_loans
        defaults
        roc_auc
        gini
        ks_statistic
        average_precision
        ap_lift;

    format roc_auc
           gini
           ks_statistic
           average_precision 10.6
           ap_lift 10.2;

run;


/* Display calibration results */

title "Out-of-Sample Calibration Metrics";

proc print data=credit.test_performance_metrics
    noobs;

    var model
        defaults
        expected_defaults
        actual_rate
        predicted_rate
        observed_expected_ratio
        brier_score;

    format actual_rate
           predicted_rate percent10.4
           expected_defaults 10.2
           observed_expected_ratio 10.4
           brier_score 12.8;

run;


/* Combine ROC curves */

data work.test_roc_curves;

    set credit.test_curve_baseline
        credit.test_curve_enhanced;

    keep model tpr fpr;

run;


/* Add starting point for both ROC curves */

data work.roc_origin;

    length model $40;

    tpr=0;
    fpr=0;

    model="Baseline Logistic";
    output;

    model="Enhanced with Fallback";
    output;

run;

data work.test_roc_plot;

    set work.roc_origin
        work.test_roc_curves;

run;


/* Plot ROC curves */

ods graphics on;

title "2025 Out-of-Sample ROC Curves";

proc sgplot data=work.test_roc_plot
    noautolegend;

    series x=fpr y=tpr /
        group=model
        name="models"
        lineattrs=(thickness=2);

    lineparm x=0 y=0 slope=1 /
        lineattrs=(pattern=shortdash
                   color=gray);

    xaxis label="False Positive Rate"
          min=0 max=1;

    yaxis label="True Positive Rate"
          min=0 max=1;

    keylegend "models" /
        location=inside
        position=bottomright;

run;

title;