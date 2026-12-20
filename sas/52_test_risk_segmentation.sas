libname credit "&project_dir.";

ods graphics on;


/* Create 10 equally sized risk groups */

proc rank data=credit.test_final_scored
    out=work.test_ranked
    groups=10
    ties=mean;

    var final_pd;
    ranks risk_decile;

run;


/* Number risk deciles from 1 to 10 */

data work.test_ranked;

    set work.test_ranked;

    risk_decile=risk_decile+1;

run;


/* Calculate risk decile statistics */

proc sql;

    create table credit.test_risk_deciles as

    select risk_decile,

           count(*) as total_loans,

           sum(default_12m) as actual_defaults,

           sum(final_pd) as expected_defaults,

           mean(default_12m) as actual_rate,

           mean(final_pd) as predicted_rate,

           min(final_pd) as minimum_pd,

           max(final_pd) as maximum_pd

    from work.test_ranked

    group by risk_decile

    order by risk_decile;

quit;


/* Calculate overall portfolio statistics */

proc sql;

    create table work.test_portfolio_totals as

    select count(*) as portfolio_loans,

           sum(default_12m) as portfolio_defaults,

           mean(default_12m)
               as portfolio_default_rate

    from credit.test_final_scored;

quit;


/* Sort from highest to lowest risk */

proc sort data=credit.test_risk_deciles
    out=work.test_deciles_desc;

    by descending risk_decile;

run;


/* Calculate cumulative gains and lift */

data credit.test_gains_lift;

    if _n_=1 then
        set work.test_portfolio_totals;

    set work.test_deciles_desc;

    retain cumulative_loans
           cumulative_defaults 0;

    cumulative_loans+total_loans;

    cumulative_defaults+actual_defaults;

    population_pct=
        cumulative_loans/portfolio_loans;

    cumulative_gain=
        cumulative_defaults/portfolio_defaults;

    decile_lift=
        actual_rate/portfolio_default_rate;

    cumulative_lift=
        cumulative_gain/population_pct;

    if expected_defaults > 0 then

        observed_expected_ratio=
            actual_defaults/expected_defaults;

    format actual_rate predicted_rate
           minimum_pd maximum_pd
           portfolio_default_rate
           population_pct cumulative_gain
           percent10.4

           expected_defaults 10.2

           decile_lift cumulative_lift
           observed_expected_ratio 10.4;

run;


/* Display risk segmentation results */

title "2025 Out-of-Sample Risk Deciles";

proc print data=credit.test_gains_lift noobs;

    var risk_decile
        total_loans
        actual_defaults
        expected_defaults
        actual_rate
        predicted_rate
        decile_lift
        observed_expected_ratio;

run;


/* Display cumulative default capture */

title "2025 Default Capture and Cumulative Lift";

proc print data=credit.test_gains_lift noobs;

    var risk_decile
        cumulative_loans
        cumulative_defaults
        population_pct
        cumulative_gain
        cumulative_lift;

run;


/* Plot observed and predicted default rates */

title "Actual vs Predicted Default Rate by Risk Decile";

proc sgplot data=credit.test_risk_deciles;

    series x=risk_decile y=actual_rate /
        markers
        legendlabel="Actual Default Rate"
        lineattrs=(thickness=2);

    series x=risk_decile y=predicted_rate /
        markers
        legendlabel="Predicted Default Rate"
        lineattrs=(thickness=2);

    xaxis label="Risk Decile"
          values=(1 to 10 by 1);

    yaxis label="Default Rate"
          min=0 grid;

    format actual_rate predicted_rate percent8.2;

run;


/* Add origin for cumulative gains curve */

data work.gains_origin;

    population_pct=0;
    cumulative_gain=0;

run;


data work.test_gains_plot;

    set work.gains_origin
        credit.test_gains_lift;

run;


title "2025 Out-of-Sample Cumulative Gains Curve";

proc sgplot data=work.test_gains_plot;

    series x=population_pct
           y=cumulative_gain /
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


/* Plot cumulative lift */

title "2025 Out-of-Sample Cumulative Lift";

proc sgplot data=credit.test_gains_lift;

    series x=population_pct
           y=cumulative_lift /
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
