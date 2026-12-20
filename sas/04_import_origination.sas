
/* STEP 5: Import 2023 Origination Data */

filename orig23 zip
"&project_dir./sample_2023.zip"
member="sample_orig_2023.txt";

data work.orig2023;

    infile orig23 dlm='|' dsd truncover lrecl=32767;

    input
        credit_score
        first_payment_date :$6.
        first_time_homebuyer :$1.
        maturity_date :$6.
        msa
        mortgage_insurance
        number_of_units
        occupancy_status :$1.
        cltv
        dti
        original_upb
        ltv
        interest_rate
        channel :$1.
        prepayment_penalty :$1.
        amortization_type :$5.
        property_state :$2.
        property_type :$2.
        postal_code :$3.
        loan_id :$12.
        loan_purpose :$1.
        loan_term
        number_of_borrowers
        seller_name :$60.
        super_conforming :$1.
        pre_harp_loan_id :$12.
        special_eligibility :$1.
        harp_indicator :$1.
        property_valuation_method
        interest_only :$1.
        vantagescore
    ;

run;

/* Inspect the dataset structure */

proc contents data=work.orig2023 varnum;
run;

/* Display the first 10 observations */

proc print data=work.orig2023(obs=10);
run;
