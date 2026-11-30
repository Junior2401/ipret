with cleaned_mode_remboursement as (
    select
        nullif(trim(CD_MODE_REMBOURSEMENT), '') as CD_MODE_REMBOURSEMENT,
        nullif(trim(regexp_replace(initcap({{ normalize_utf8_text('LB_MODE_REMBOURSEMENT') }}), '\\s+', ' ')), '') as LB_MODE_REMBOURSEMENT
    from {{ source('bronze', 'MODE_REMBOURSEMENT') }}
)
select *,
       row_number() over (
            partition by CD_MODE_REMBOURSEMENT
            order by LB_MODE_REMBOURSEMENT
       ) as rn
from cleaned_mode_remboursement
