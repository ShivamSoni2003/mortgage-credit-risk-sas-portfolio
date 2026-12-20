
/* Inspect all Freddie Mac ZIP files */

%macro inspect(year);

filename zip&year zip
"&project_dir./sample_&year..zip";

data _null_;
    zipid = dopen("zip&year");

    if zipid > 0 then do;
        total = dnum(zipid);

        put "================================";
        put "&year ZIP FILE CONTENTS:";

        do i = 1 to total;
            filename = dread(zipid, i);
            put filename;
        end;

        rc = dclose(zipid);
    end;
    else put "Could not open &year ZIP file.";

run;

%mend;

%inspect(2023);
%inspect(2024);
%inspect(2025);
