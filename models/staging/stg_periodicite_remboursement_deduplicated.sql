with cleaned_periodicite_remboursement as (
    select
        nullif(trim(CD_PERIODICITE_REMBOURSEMENT), '') as CD_PERIODICITE_REMBOURSEMENT,
        nullif(trim(regexp_replace(initcap({{ normalize_utf8_text('LB_PERIODICITE_REMBOURSEMENT') }}), '\\s+', ' ')), '') as LB_PERIODICITE_REMBOURSEMENT
    from {{ source('bronze', 'PERIODICITE_REMBOURSEMENT') }}
)
select *,
       row_number() over (
            partition by CD_PERIODICITE_REMBOURSEMENT
            order by LB_PERIODICITE_REMBOURSEMENT
       ) as rn
from cleaned_periodicite_remboursement
