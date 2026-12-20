libname credit "&project_dir.";

ods graphics on;


/* Calculate portfolio totals */

proc sql;

    create table work.portfolio_totals as

    select model,
           sum(total_loans) as portfolio_loans,
           sum(actual_defaults) as portfolio_defaults

    from credit.validation_risk_deciles

    group by model;

quit;


/* Combine risk deciles with portfolio totals */

proc sql;

    create table work.lift_base as

    select a.*,
           b.portfolio_loans,
           b.portfolio_defaults

    from credit.validation_risk_deciles as a

    inner join work.portfolio_totals as b

        on a.model = b.model

    order by a.model, a.risk_decile desc;

quit;


/* Calculate cumulative gains and lift */

data credit.validation_gains_lift;

    set work.lift_base;

    by model descending risk_decile;

    retain cumulative_loans
           cumulative_defaults;

    if first.model then do;

        cumulative_loans = 0;
        cumulative_defaults = 0;

    end;

    cumulative_loans + total_loans;

    cumulative_defaults + actual_defaults;


    /* Percentage of portfolio reviewed */

    population_pct =
        cumulative_loans / portfolio_loans;


    /* Percentage of defaults captured */

    cumulative_gain =
        cumulative_defaults / portfolio_defaults;


    /* Overall portfolio default rate */

    portfolio_default_rate =
        portfolio_defaults / portfolio_loans;


    /* Individual decile lift */

    decile_lift =
        actual_rate / portfolio_default_rate;


    /* Cumulative lift */

    cumulative_lift =
        cumulative_gain / population_pct;


    format population_pct
           cumulative_gain
           portfolio_default_rate
           actual_rate
           predicted_rate percent10.4

           decile_lift
           cumulative_lift 8.4;

run;


/* Display complete gains and lift table */

title "Validation Cumulative Gains and Lift";

proc print data=credit.validation_gains_lift
    noobs;

    var model
        risk_decile
        total_loans
        actual_defaults
        actual_rate
        decile_lift
        cumulative_loans
        cumulative_defaults
        population_pct
        cumulative_gain
        cumulative_lift;

run;


/* Compare key portfolio review percentages */

title "Default Capture at Key Review Percentages";

proc print data=credit.validation_gains_lift
    noobs;

    where risk_decile in (10,9,8,6,1);

    var model
        population_pct
        cumulative_loans
        cumulative_defaults
        cumulative_gain
        cumulative_lift;

run;


/* Add starting point for gains chart */

data work.gains_origin;

    set work.portfolio_totals;

    population_pct = 0;
    cumulative_gain = 0;

run;


data work.gains_plot;

    set work.gains_origin
        credit.validation_gains_lift;

run;


proc sort data=work.gains_plot;

    by model population_pct;

run;


/* Cumulative gains chart */

title "Mortgage Default Cumulative Gains Curve";

proc sgplot data=work.gains_plot;

    series x=population_pct
           y=cumulative_gain /

        group=model
        markers
        lineattrs=(thickness=2);

    lineparm x=0 y=0 slope=1 /

        lineattrs=(pattern=shortdash color=gray);

    xaxis label="Percentage of Portfolio Reviewed"
          min=0 max=1 grid;

    yaxis label="Percentage of Defaults Captured"
          min=0 max=1 grid;

    format population_pct
           cumulative_gain percent8.0;

run;


/* Cumulative lift chart */

title "Mortgage Default Cumulative Lift Curve";

proc sgplot data=credit.validation_gains_lift;

    series x=population_pct
           y=cumulative_lift /

        group=model
        markers
        lineattrs=(thickness=2);

    refline 1 / axis=y

        label="Random Selection"
        lineattrs=(pattern=shortdash color=gray);

    xaxis label="Percentage of Portfolio Reviewed"
          min=0 max=1 grid;

    yaxis label="Cumulative Lift"
          min=0 grid;

    format population_pct percent8.0;

run;

title;