libname credit "&project_dir.";


/* Retrieve previously calculated validation thresholds */

title "Previously Established Validation Thresholds";

proc print data=credit.validation_precision_recall noobs;

    var model best_threshold best_f1
        best_precision best_recall;

    format best_threshold best_precision
           best_recall percent12.6
           best_f1 12.8;

run;


/* Prepare both models' test predictions */

data work.test_classification_long;

    set credit.test_final_scored;

    length model $40;

    model="Baseline";
    predicted_pd=baseline_pd;
    output;

    model="Enhanced_Fallback";
    predicted_pd=final_pd;
    output;

    keep loan_id default_12m model predicted_pd;

run;


/* Apply validation thresholds to test predictions */

proc sql;

    create table work.test_threshold_data as

    select a.*,
           b.best_threshold as threshold

    from work.test_classification_long as a

    left join credit.validation_precision_recall as b

        on upcase(strip(a.model)) =
           upcase(strip(b.model));

quit;


/* Generate binary classifications */

data credit.test_classifications;

    set work.test_threshold_data;

    if not missing(predicted_pd)
       and not missing(threshold) then

        predicted_default =
            (predicted_pd >= threshold);

    else predicted_default=.;

run;


/* Verify classification coverage */

title "Classification Coverage";

proc sql;

    select model,

           count(*) as total_loans,

           min(threshold) as threshold
               format=percent12.6,

           sum(missing(threshold))
               as missing_thresholds,

           sum(missing(predicted_default))
               as missing_classifications

    from credit.test_classifications

    group by model;

quit;


/* Construct confusion matrices */

title "2025 Test Confusion Matrices";

proc freq data=credit.test_classifications;

    tables model*default_12m*predicted_default
        / missing norow nocol nopercent;

run;


/* Calculate confusion matrix components */

proc sql;

    create table work.confusion_counts as

    select model,

           min(threshold) as threshold,

           count(*) as total_loans,

           sum(default_12m=1 and
               predicted_default=1) as tp,

           sum(default_12m=0 and
               predicted_default=1) as fp,

           sum(default_12m=0 and
               predicted_default=0) as tn,

           sum(default_12m=1 and
               predicted_default=0) as fn

    from credit.test_classifications

    where predicted_default in (0,1)
      and default_12m in (0,1)

    group by model;

quit;


/* Calculate classification performance */

data credit.test_classification_metrics;

    set work.confusion_counts;

    if tp+fp > 0 then
        precision=tp/(tp+fp);

    if tp+fn > 0 then
        recall=tp/(tp+fn);

    if tn+fp > 0 then
        specificity=tn/(tn+fp);

    if 2*tp+fp+fn > 0 then
        f1_score=2*tp/(2*tp+fp+fn);

    accuracy=(tp+tn)/total_loans;

    balanced_accuracy=(recall+specificity)/2;

    flagged_rate=(tp+fp)/total_loans;

    false_positive_rate=1-specificity;

    format threshold precision recall
           specificity f1_score accuracy
           balanced_accuracy flagged_rate
           false_positive_rate percent10.4;

run;


/* Display confusion matrix counts */

title "Final Test Classification Counts";

proc print data=credit.test_classification_metrics
    noobs;

    var model threshold total_loans
        tp fp tn fn;

run;


/* Display classification performance */

title "Final Test Classification Performance";

proc print data=credit.test_classification_metrics
    noobs;

    var model precision recall specificity
        f1_score accuracy balanced_accuracy
        flagged_rate false_positive_rate;

run;

title;