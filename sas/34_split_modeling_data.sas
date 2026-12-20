
libname credit "&project_dir.";


/* Split data chronologically */

data credit.train_data
     credit.validation_data
     credit.test_data;

    set credit.modeling_data;

    if cohort_year = 2023 then
        output credit.train_data;

    else if cohort_year = 2024 then
        output credit.validation_data;

    else if cohort_year = 2025 then
        output credit.test_data;

run;


/* Verify dataset sizes and default rates */

proc sql;

    select "Training" as dataset length=15,
           count(*) as total_loans,
           sum(default_12m = 1) as defaults,
           sum(default_12m = 0) as nondefaults,
           mean(default_12m)*100
               as default_rate format=8.4

    from credit.train_data

    union all

    select "Validation",
           count(*),
           sum(default_12m = 1),
           sum(default_12m = 0),
           mean(default_12m)*100

    from credit.validation_data

    union all

    select "Testing",
           count(*),
           sum(default_12m = 1),
           sum(default_12m = 0),
           mean(default_12m)*100

    from credit.test_data;

quit;


/* Check for overlapping loans */

proc sql;

    select count(*) as train_validation_overlap
    from credit.train_data as a
    inner join credit.validation_data as b
        on a.loan_id = b.loan_id;

    select count(*) as train_test_overlap
    from credit.train_data as a
    inner join credit.test_data as b
        on a.loan_id = b.loan_id;

    select count(*) as validation_test_overlap
    from credit.validation_data as a
    inner join credit.test_data as b
        on a.loan_id = b.loan_id;

quit;


/* Examine missing training predictors */

proc means data=credit.train_data
    n nmiss mean std min median max;

    var credit_score
        dti
        ltv
        cltv
        original_upb
        interest_rate
        loan_term
        number_of_borrowers;

run;
