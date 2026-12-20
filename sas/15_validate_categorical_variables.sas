
/* Assign permanent library */

libname credit "&project_dir.";

/* Examine categorical predictor variables */

proc freq data=credit.orig_clean;

    tables occupancy_status
           loan_purpose
           property_type
           first_time_homebuyer
           channel
           amortization_type
           special_eligibility
           / missing;

run;

/* Examine remaining numerical predictors */

proc means data=credit.orig_clean
    n nmiss mean std min median max;

    var mortgage_insurance
        number_of_units
        number_of_borrowers
        loan_term
        original_upb
        interest_rate;

run;
