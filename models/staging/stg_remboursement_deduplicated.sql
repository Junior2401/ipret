with cleaned_remboursement as (
    select
        nullif(trim(ID_REMBOURSEMENT), '') as ID_REMBOURSEMENT,
        {{ normalize_date('DT_REMBOURSEMENT') }} as DT_REMBOURSEMENT,
        {{ normalize_amount('MT_REMBOURSE') }} as MT_REMBOURSE,
        {{ normalize_amount('MT_CAPITAL_PAYE') }} as MT_CAPITAL_PAYE,
        {{ normalize_amount('MT_INTERET_PAYE') }} as MT_INTERET_PAYE,
        nullif(trim(CD_MODE_REMBOURSEMENT), '') as CD_MODE_REMBOURSEMENT,
        nullif(trim(ID_PRET), '') as ID_PRET
    from {{ source('bronze', 'REMBOURSEMENT') }}
)
select *,
       row_number() over (
            partition by ID_REMBOURSEMENT
            order by
                DT_REMBOURSEMENT,
                MT_REMBOURSE,
                MT_CAPITAL_PAYE,
                MT_INTERET_PAYE,
                CD_MODE_REMBOURSEMENT,
                ID_PRET
       ) as rn
from cleaned_remboursement
