
/* Create a reusable origination import macro */

%macro import_orig(year);

    filename orig zip
    "&project_dir./sample_&year..zip"
    member="sample_orig_&year..txt";

    data work.orig&year.;

        infile orig dlm='|' dsd truncover lrecl=32767;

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

    filename orig clear;

%mend;

/* Import both years */

%import_orig(2024);
%import_orig(2025);

/* Verify both datasets */

proc contents data=work.orig2024 varnum;
run;

proc contents data=work.orig2025 varnum;
run;

/* Display sample observations */

proc print data=work.orig2024(obs=5);
run;

proc print data=work.orig2025(obs=5);
run;
