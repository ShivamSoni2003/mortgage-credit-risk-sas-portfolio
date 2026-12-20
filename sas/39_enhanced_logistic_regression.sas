
libname credit "&project_dir.";


/* Prepare categorical predictors */

data credit.train_enhanced;

    set credit.train_prepared;

    length eligibility_group $8;

    if missing(special_eligibility) then
        eligibility_group = "BLANK";

    else if special_eligibility in ('F','H') then
        eligibility_group = special_eligibility;

    else eligibility_group = "OTHER";

run;


/* Train enhanced logistic regression model */

title "Enhanced Mortgage Default Logistic Regression";

proc logistic data=credit.train_enhanced
    outmodel=credit.enhanced_model
    plots(only maxpoints=none)=roc;

    class occupancy_status(ref='P')
          loan_purpose(ref='P')
          property_type(ref='SF')
          first_time_homebuyer(ref='N')
          channel(ref='R')
          eligibility_group(ref='BLANK')
          / param=ref;

    model default_12m(event='1') =
        credit_score
        dti
        cltv
        original_upb
        interest_rate
        loan_term
        number_of_borrowers
        occupancy_status
        loan_purpose
        property_type
        first_time_homebuyer
        channel
        eligibility_group
        / clodds=wald;

    units credit_score=10
          dti=5
          cltv=5
          original_upb=50000
          interest_rate=1
          loan_term=12
          number_of_borrowers=1;

    output out=credit.train_enhanced_scored
        p=predicted_pd;

run;


/* Examine predicted probabilities */

title "Enhanced Model Predicted Default Probabilities";

proc means data=credit.train_enhanced_scored
    n nmiss mean std min median p90 p95 p99 max;

    var predicted_pd;

run;


/* Compare predictions by actual default status */

title "Enhanced Predicted PD by Actual Outcome";

proc means data=credit.train_enhanced_scored
    n mean median min max;

    class default_12m;

    var predicted_pd;

run;


title;
