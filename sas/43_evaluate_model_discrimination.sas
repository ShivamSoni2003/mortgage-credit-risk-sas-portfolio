libname credit "&project_dir.";

ods graphics on;


/* Calculate model discrimination metrics */

%macro evaluate_model(score, name);

    /* Group identical predicted probabilities */

    proc sql;

        create table work.groups_&name as

        select &score as threshold,
               sum(default_12m = 1) as defaults,
               sum(default_12m = 0) as nondefaults

        from credit.validation_final_scored

        where not missing(&score)
              and default_12m in (0,1)

        group by &score

        order by threshold desc;


        select sum(defaults),
               sum(nondefaults)

        into :total_defaults trimmed,
             :total_nondefaults trimmed

        from work.groups_&name;

    quit;


    /* Calculate ROC curve, AUC and KS */

    data work.roc_&name
         work.metrics_&name;

        length model $20;

        retain cumulative_defaults 0
               cumulative_nondefaults 0
               previous_tpr 0
               previous_fpr 0
               auc 0
               ks 0
               ks_threshold .;

        set work.groups_&name end=last;

        model = "&name";

        if _n_ = 1 then do;

            tpr = 0;
            fpr = 0;

            output work.roc_&name;

        end;

        cumulative_defaults + defaults;

        cumulative_nondefaults + nondefaults;

        tpr = cumulative_defaults / &total_defaults;

        fpr = cumulative_nondefaults / &total_nondefaults;


        /* Trapezoidal AUC calculation */

        auc + (fpr - previous_fpr) *
              (tpr + previous_tpr) / 2;


        /* Maximum KS separation */

        separation = abs(tpr - fpr);

        if separation > ks then do;

            ks = separation;
            ks_threshold = threshold;

        end;

        previous_tpr = tpr;
        previous_fpr = fpr;

        output work.roc_&name;


        /* Final model statistics */

        if last then do;

            gini = 2 * auc - 1;

            total_loans = &total_defaults +
                          &total_nondefaults;

            total_events = &total_defaults;

            output work.metrics_&name;

        end;

        format auc gini ks 8.4
               ks_threshold percent10.4;

    run;

%mend;


/* Evaluate both scoring strategies */

%evaluate_model(baseline_pd, Baseline);

%evaluate_model(final_pd, Enhanced_Fallback);


/* Save model performance statistics */

data credit.validation_discrimination;

    set work.metrics_Baseline
        work.metrics_Enhanced_Fallback;

    keep model total_loans total_events
         auc gini ks ks_threshold;

run;


/* Display model comparison */

title "Validation Model Discrimination Comparison";

proc print data=credit.validation_discrimination
    noobs label;

    var model
        total_loans
        total_events
        auc
        gini
        ks
        ks_threshold;

    label auc = "ROC-AUC"
          gini = "Gini Coefficient"
          ks = "KS Statistic"
          ks_threshold = "KS Threshold";

run;


/* Combine ROC curves */

data work.roc_comparison;

    set work.roc_Baseline
        work.roc_Enhanced_Fallback;

run;


/* Plot ROC curves */

title "ROC Curve - Validation Model Comparison";

proc sgplot data=work.roc_comparison;

    series x=fpr y=tpr /
        group=model
        lineattrs=(thickness=2);

    lineparm x=0 y=0 slope=1 /
        lineattrs=(pattern=shortdash color=gray);

    xaxis label="False Positive Rate"
          min=0 max=1 grid;

    yaxis label="True Positive Rate"
          min=0 max=1 grid;

    keylegend / location=inside
                position=bottomright;

run;

title;