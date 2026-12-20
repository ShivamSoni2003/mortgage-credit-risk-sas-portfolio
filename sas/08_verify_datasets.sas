
/* Verify all imported datasets */

proc sql;
    select memname, nobs, nvar
    from dictionary.tables
    where libname = 'WORK'
    and memname in (
        'ORIG2023',
        'ORIG2024',
        'ORIG2025',
        'PERF2023',
        'PERF2024',
        'PERF2025'
    )
    order by memname;
quit;
