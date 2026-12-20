libname credit "&project_dir.";

ods graphics on;


/* Evaluate model calibration */

%macro calibration(score, name);

    data work.calibration_&name;

        set credit.validation_final_scored;

        length model $20;

        model = "&name";

        if default_12m in (0,1)
           and not missing(&score)
           and &score >= 0
           and &score <= 1;

        predicted_pd = &score;

        /* Prevent log of zero */

        adjusted_pd = max(0.00000001,
                      min(0.99999999, predicted_pd));

        /* Calculate prediction errors */

        squared_error =
            (default_12m - predicted_pd)**2;

        log_loss =
            -(default_12m * log(adjusted_pd)
            + (1-default_12m) *
              log(1-adjusted_pd));

    run;


    /* Overall calibration statistics */

    proc sql;

        create table work.cal_metrics_&name as

        select model,
               count(*) as total_loans,
               sum(default_12m) as actual_defaults,
               sum(predicted_pd) as expected_defaults,
               mean(default_12m) as actual_rate,
               mean(predicted_pd) as predicted_rate,
               mean(squared_error) as brier_score,
               mean(log_loss) as log_loss,

               calculated actual_defaults /
               calculated expected_defaults
                   as observed_expected_ratio,

               calculated actual_rate *
               (1-calculated actual_rate)
                   as reference_brier,

               1 - calculated brier_score /
                   calculated reference_brier
                   as brier_skill_score

        from work.calibration_&name

        group by model;

    quit;


    /* Divide borrowers into ten risk groups */

    proc rank data=work.calibration_&name
              out=work.ranked_&name
              groups=10;

        var predicted_pd;

        ranks risk_group;

    run;


    /* Calculate calibration by risk group */

    proc sql;

        create table work.deciles_&name as

        select model,
               risk_group + 1 as risk_decile,
               count(*) as total_loans,
               sum(default_12m) as actual_defaults,
               sum(predicted_pd) as expected_defaults,
               mean(default_12m) as actual_rate,
               mean(predicted_pd) as predicted_rate

        from work.ranked_&name

        group by model, risk_group

        order by risk_group;

    quit;

%mend;


/* Evaluate both models */

%calibration(baseline_pd, Baseline);

%calibration(final_pd, Enhanced_Fallback);


/* Save overall calibration results */

data credit.validation_calibration;

    set work.cal_metrics_Baseline
        work.cal_metrics_Enhanced_Fallback;

    format actual_rate predicted_rate percent10.4
           expected_defaults 10.2
           brier_score reference_brier log_loss 12.8
           observed_expected_ratio 8.4
           brier_skill_score percent10.4;

run;


/* Save risk decile results */

data credit.validation_risk_deciles;

    set work.deciles_Baseline
        work.deciles_Enhanced_Fallback;

    format actual_rate predicted_rate percent10.4
           expected_defaults 10.2;

run;


/* Display overall calibration */

title "Validation Model Calibration Comparison";

proc print data=credit.validation_calibration
    noobs;

run;


/* Display risk deciles */

title "Observed and Predicted Default Rates by Decile";

proc print data=credit.validation_risk_deciles
    noobs;

run;


/* Calibration plot */

title "Mortgage Default Model Calibration Curve";

proc sgplot data=credit.validation_risk_deciles;

    series x=predicted_rate y=actual_rate /
        group=model
        markers
        lineattrs=(thickness=2);

    lineparm x=0 y=0 slope=1 /
        lineattrs=(pattern=shortdash color=gray);

    xaxis label="Predicted Default Rate"
          min=0 grid;

    yaxis label="Observed Default Rate"
          min=0 grid;

    format predicted_rate actual_rate percent8.2;

run;

title;