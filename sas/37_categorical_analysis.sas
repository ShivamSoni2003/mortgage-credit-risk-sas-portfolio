
libname credit "&project_dir.";


/* Confirm VIF after removing LTV */

title "Adjusted Variance Inflation Factors";

proc reg data=credit.train_prepared plots=none;

    model default_12m =
        credit_score
        dti
        cltv
        original_upb
        interest_rate
        loan_term
        number_of_borrowers
        / vif tol;

run;
quit;


/* Examine categorical predictors */

title "Categorical Variables and Mortgage Default";

proc freq data=credit.train_prepared;

    tables occupancy_status * default_12m
           loan_purpose * default_12m
           property_type * default_12m
           first_time_homebuyer * default_12m
           channel * default_12m
           special_eligibility * default_12m
           / chisq missing nocol nopercent;

run;


/* Create a reusable default rate macro */

%macro default_rates(variable);

    title "Default Rates by &variable";

    proc sql;

        select &variable,
               count(*) as total_loans,
               sum(default_12m = 1) as defaults,
               mean(default_12m) as default_rate
                   format=percent8.3

        from credit.train_prepared

        group by &variable

        order by default_rate desc;

    quit;

%mend;


/* Calculate default rates by category */

%default_rates(occupancy_status);

%default_rates(loan_purpose);

%default_rates(property_type);

%default_rates(first_time_homebuyer);

%default_rates(channel);

%default_rates(special_eligibility);


title;
