
libname credit "&project_dir.";


/* Merge origination data with finalized default target */

proc sql;

    create table credit.modeling_data as

    select o.*,

           t.default_12m_final as default_12m

    from credit.orig_clean as o

    inner join credit.default_target_final as t

        on o.loan_id = t.loan_id

        and o.cohort_year = t.cohort_year

    where t.default_12m_final in (0, 1);

quit;


/* Verify dataset integrity */

proc sql;

    select count(*) as total_loans,

           count(distinct loan_id)
               as unique_loans,

           sum(missing(loan_id))
               as missing_loan_ids,

           sum(default_12m = 1)
               as defaults,

           sum(default_12m = 0)
               as nondefaults,

           sum(missing(default_12m))
               as missing_targets,

           mean(default_12m) * 100
               as default_rate format=8.4

    from credit.modeling_data;

quit;


/* Verify distribution by cohort */

proc freq data=credit.modeling_data;

    tables cohort_year * default_12m

           / norow nocol nopercent;

run;


/* Examine numerical predictor variables */

proc means data=credit.modeling_data

    n nmiss mean std min median max;

    var credit_score
        dti
        ltv
        cltv
        original_upb
        interest_rate
        loan_term
        number_of_borrowers;

run;


/* Examine dataset structure */

proc contents data=credit.modeling_data varnum;

run;


/* Preview the modeling dataset */

proc print data=credit.modeling_data(obs=10);

    var loan_id cohort_year
        credit_score dti ltv cltv
        original_upb interest_rate
        default_12m;

run;
