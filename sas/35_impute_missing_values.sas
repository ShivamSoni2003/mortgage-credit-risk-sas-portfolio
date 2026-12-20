
libname credit "&project_dir.";


/* Calculate medians using training data only */

proc means data=credit.train_data noprint;

    var credit_score dti;

    output out=credit.imputation_values
        median=median_credit_score median_dti;

run;


/* Display imputation values */

proc print data=credit.imputation_values;
run;


/* Create a reusable imputation macro */

%macro impute(input_data, output_data);

    data credit.&output_data;

        if _n_ = 1 then
            set credit.imputation_values
                (keep=median_credit_score median_dti);

        set credit.&input_data;

        /* Identify originally missing values */

        credit_score_missing = missing(credit_score);
        dti_missing = missing(dti);


        /* Replace missing values with training medians */

        if missing(credit_score) then
            credit_score = median_credit_score;

        if missing(dti) then
            dti = median_dti;


        drop median_credit_score median_dti;

    run;

%mend;


/* Apply identical imputation to all three datasets */

%impute(train_data, train_prepared);

%impute(validation_data, validation_prepared);

%impute(test_data, test_prepared);


/* Verify imputation results */

%macro verify(dataset);

    title "Imputation Results: &dataset";

    proc sql;

        select count(*) as total_loans,

               sum(credit_score_missing)
                   as credit_scores_imputed,

               sum(dti_missing)
                   as dti_values_imputed,

               sum(missing(credit_score))
                   as remaining_missing_credit,

               sum(missing(dti))
                   as remaining_missing_dti,

               sum(default_12m = 1)
                   as defaults

        from credit.&dataset;

    quit;

    proc means data=credit.&dataset
        n nmiss mean std min median max;

        var credit_score dti ltv cltv
            original_upb interest_rate
            loan_term number_of_borrowers;

    run;

%mend;


%verify(train_prepared);

%verify(validation_prepared);

%verify(test_prepared);

title;
