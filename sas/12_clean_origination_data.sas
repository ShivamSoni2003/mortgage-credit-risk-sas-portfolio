
/* Assign permanent library */

libname credit "&project_dir.";

/* Clean and combine origination datasets */

data credit.orig_clean;

    set credit.orig2023(in=y23)
        credit.orig2024(in=y24)
        credit.orig2025(in=y25);

    /* Identify loan cohort */

    if y23 then cohort_year = 2023;
    if y24 then cohort_year = 2024;
    if y25 then cohort_year = 2025;

    /* Replace special missing-value codes */

    if credit_score = 9999 then credit_score = .;
    if dti = 999 then dti = .;
    if ltv = 999 then ltv = .;
    if cltv = 999 then cltv = .;

run;

/* Verify cleaned data */

proc means data=credit.orig_clean
    n nmiss mean std min median max;

    class cohort_year;

    var credit_score dti ltv cltv;

run;
