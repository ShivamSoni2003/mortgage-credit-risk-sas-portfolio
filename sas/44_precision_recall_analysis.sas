libname credit "&project_dir.";

ods graphics on;


/* Calculate precision-recall metrics */

%macro evaluate_pr(score, name);

    proc sql;

        create table work.pr_groups_&name as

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

        from work.pr_groups_&name;

    quit;


    /* Calculate precision, recall and average precision */

    data work.pr_&name
         work.pr_metrics_&name;

        length model $20;

        retain cumulative_defaults 0
               cumulative_nondefaults 0
               previous_recall 0
               average_precision 0
               best_f1 0
               best_threshold .
               best_precision .
               best_recall .;

        set work.pr_groups_&name end=last;

        model = "&name";

        cumulative_defaults + defaults;

        cumulative_nondefaults + nondefaults;

        precision = cumulative_defaults /
                    (cumulative_defaults +
                     cumulative_nondefaults);

        recall = cumulative_defaults /
                 &total_defaults;


        /* Calculate average precision */

        average_precision +
            (recall - previous_recall) * precision;

        previous_recall = recall;


        /* Calculate F1 score */

        if precision + recall > 0 then

            f1 = 2 * precision * recall /
                 (precision + recall);

        else f1 = 0;


        /* Identify maximum F1 score */

        if f1 > best_f1 then do;

            best_f1 = f1;

            best_threshold = threshold;

            best_precision = precision;

            best_recall = recall;

        end;

        output work.pr_&name;


        /* Save final model metrics */

        if last then do;

            total_loans = &total_defaults +
                          &total_nondefaults;

            total_events = &total_defaults;

            default_rate = total_events /
                           total_loans;

            ap_lift = average_precision /
                      default_rate;

            output work.pr_metrics_&name;

        end;

        format average_precision
               best_f1
               best_precision
               best_recall 8.4

               best_threshold
               default_rate percent10.4

               ap_lift 8.2;

    run;

%mend;


/* Evaluate both models */

%evaluate_pr(baseline_pd, Baseline);

%evaluate_pr(final_pd, Enhanced_Fallback);


/* Save permanent results */

data credit.validation_precision_recall;

    set work.pr_metrics_Baseline
        work.pr_metrics_Enhanced_Fallback;

    keep model
         total_loans
         total_events
         default_rate
         average_precision
         ap_lift
         best_f1
         best_threshold
         best_precision
         best_recall;

run;


/* Display model comparison */

title "Validation Precision-Recall Comparison";

proc print data=credit.validation_precision_recall
    noobs label;

    label average_precision = "Average Precision"
          ap_lift = "AP Lift over Random"
          best_f1 = "Maximum F1"
          best_threshold = "F1 Threshold"
          best_precision = "Precision at Maximum F1"
          best_recall = "Recall at Maximum F1";

run;


/* Combine precision-recall curves */

data work.pr_comparison;

    set work.pr_Baseline
        work.pr_Enhanced_Fallback;

run;


/* Plot precision-recall curves */

title "Precision-Recall Curve - Validation Models";

proc sgplot data=work.pr_comparison;

    series x=recall y=precision /
        group=model
        lineattrs=(thickness=2);

    refline 0.005807 / axis=y
        label="Random Model"
        lineattrs=(pattern=shortdash color=gray);

    xaxis label="Recall"
          min=0 max=1 grid;

    yaxis label="Precision"
          min=0 max=1 grid;

    keylegend / location=inside
                position=topright;

run;

title;