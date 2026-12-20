
/* STEP 3: Identify all data columns */

/* Origination record */

filename orig23 zip
"&project_dir./sample_2023.zip"
member="sample_orig_2023.txt";

data _null_;
    infile orig23 lrecl=32767 obs=1;
    input;

    put "===== ORIGINATION COLUMNS =====";

    total = countc(_infile_,'|') + 1;

    do i = 1 to total;
        field = scan(_infile_,i,'|','m');
        put i= field=;
    end;
run;


/* Performance record */

filename perf23 zip
"&project_dir./sample_2023.zip"
member="sample_perf_2023.txt";

data _null_;
    infile perf23 lrecl=32767 obs=1;
    input;

    put "===== PERFORMANCE COLUMNS =====";

    total = countc(_infile_,'|') + 1;

    do i = 1 to total;
        field = scan(_infile_,i,'|','m');
        put i= field=;
    end;
run;
