
libname credit "&project_dir.";


/* Examine correlations between numerical predictors */

title "Pearson Correlation Matrix";

proc corr data=credit.train_prepared
    pearson nosimple;

    var credit_score
        dti
        ltv
        cltv
        original_upb
        interest_rate
        loan_term
        number_of_borrowers;

run;


/* Examine correlations with mortgage default */

title "Correlation with 12-Month Default";

proc corr data=credit.train_prepared
    pearson nosimple;

    var credit_score
        dti
        ltv
        cltv
        original_upb
        interest_rate
        loan_term
        number_of_borrowers;

    with default_12m;

run;


/* Check multicollinearity using VIF */

title "Variance Inflation Factor Analysis";

proc reg data=credit.train_prepared;

    model default_12m =
        credit_score
        dti
        ltv
        cltv
        original_upb
        interest_rate
        loan_term
        number_of_borrowers
        / vif tol;

run;
quit;


/* Compare borrowers who defaulted
   with borrowers who did not default */

title "Borrower Characteristics by Default Status";

proc means data=credit.train_prepared
    n mean std median min max;

    class default_12m;

    var credit_score
        dti
        ltv
        cltv
        original_upb
        interest_rate
        loan_term
        number_of_borrowers;

run;

title;
