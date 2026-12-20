
/* Assign permanent library */

libname credit "&project_dir.";

/* Identify potentially unusual values */

proc sql;

    select cohort_year,
        count(*) as total_loans,

        sum(credit_score < 300 and
            not missing(credit_score))
            as fico_below_300,

        sum(credit_score > 850)
            as fico_above_850,

        sum(dti > 50)
            as high_dti,

        sum(ltv > 100)
            as high_ltv,

        sum(cltv > 100)
            as high_cltv,

        sum(original_upb <= 0 and
            not missing(original_upb))
            as invalid_balance,

        sum(interest_rate <= 0 and
            not missing(interest_rate))
            as nonpositive_rate

    from credit.orig_clean
    group by cohort_year;

quit;

/* Examine loans with unusually high LTV */

proc print data=credit.orig_clean(obs=20);

    where ltv > 100;

    var loan_id cohort_year credit_score
        dti ltv cltv original_upb
        loan_purpose special_eligibility;

run;
