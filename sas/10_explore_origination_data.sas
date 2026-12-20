
/* Assign permanent library */

libname credit "&project_dir.";

/* Explore 2023 mortgage origination data */

proc means data=credit.orig2023
    n nmiss mean std min p25 median p75 max;

    var credit_score
        dti
        ltv
        cltv
        original_upb
        interest_rate
        loan_term
        number_of_borrowers;

run;
