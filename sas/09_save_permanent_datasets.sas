
/* Create a permanent SAS library */

libname credit "&project_dir.";

/* Copy all six datasets into the permanent library */

proc copy in=work out=credit;
    select orig2023 orig2024 orig2025
           perf2023 perf2024 perf2025;
run;

/* Verify permanent datasets */

proc contents data=credit._all_ nods;
run;
