
/* FREDDIE MAC CREDIT RISK PROJECT */
/* STEP 2: Inspect raw mortgage records */

/* 2023 Origination File */

filename orig23 zip
"&project_dir./sample_2023.zip"
member="sample_orig_2023.txt";

data _null_;
    infile orig23 lrecl=32767 obs=2;
    input;
    put "2023 ORIGINATION RECORD:";
    put _infile_;
run;

/* 2023 Performance File */

filename perf23 zip
"&project_dir./sample_2023.zip"
member="sample_perf_2023.txt";

data _null_;
    infile perf23 lrecl=32767 obs=2;
    input;
    put "2023 PERFORMANCE RECORD:";
    put _infile_;
run;
