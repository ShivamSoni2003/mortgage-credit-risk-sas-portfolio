
/* Create a reusable performance import macro */

%macro import_perf(year);

    filename perf zip
    "&project_dir./sample_&year..zip"
    member="sample_perf_&year..txt";

    data work.perf&year.;

        infile perf dlm='|' dsd truncover lrecl=32767;

        input
            loan_id :$12.
            reporting_period :$6.
            current_upb
            delinquency_status :$3.
            loan_age
            remaining_months
            repurchase_flag :$1.
            modification_flag :$1.
            zero_balance_code :$2.
            zero_balance_date :$6.
        ;

    run;

    filename perf clear;

%mend;

/* Execute the macro for each year */

%import_perf(2024);
%import_perf(2025);

/* Verify both datasets */

proc contents data=work.perf2024 varnum;
run;

proc contents data=work.perf2025 varnum;
run;
