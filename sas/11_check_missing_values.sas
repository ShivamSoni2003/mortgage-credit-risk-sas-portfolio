
/* Assign permanent library */

libname credit "&project_dir.";

/* Count special missing-value indicators */

%macro check_missing(year);

    title "Missing Value Analysis - &year.";

    proc sql;
        select
            count(*) as total_loans,
            sum(credit_score = 9999) as missing_credit_score,
            sum(dti = 999) as missing_dti,
            sum(ltv = 999) as missing_ltv,
            sum(cltv = 999) as missing_cltv
        from credit.orig&year.;
    quit;

%mend;

%check_missing(2023);
%check_missing(2024);
%check_missing(2025);

title;
