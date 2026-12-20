
/* Import 2023 Performance Data */

filename perf23 zip
"&project_dir./sample_2023.zip"
member="sample_perf_2023.txt";

data work.perf2023;

    infile perf23 dlm='|' dsd truncover lrecl=32767;

    input
        loan_id :$12.
        reporting_period :$6.
        current_upb
        delinquency_status :$3.
        loan_age
        remaining_months
        defect_settlement_date :$6.
        modification_flag :$1.
        zero_balance_code :$2.
        zero_balance_date :$6.
    ;

run;

/* Inspect dataset structure */

proc contents data=work.perf2023 varnum;
run;

/* Display first 20 observations */

proc print data=work.perf2023(obs=20);
run;
