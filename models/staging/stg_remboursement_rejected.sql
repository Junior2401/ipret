{{
    config(
        materialized='incremental',
        unique_key='rejection_id'
    )
}}
select
    {{ generate_surrogate_key(['ID_REMBOURSEMENT', 'DT_REMBOURSEMENT', 'ID_PRET', 'rn']) }} as rejection_id,
    ID_REMBOURSEMENT,
    DT_REMBOURSEMENT,
    MT_REMBOURSE,
    MT_CAPITAL_PAYE,
    MT_INTERET_PAYE,
    CD_MODE_REMBOURSEMENT,
    ID_PRET,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    case
        when ID_REMBOURSEMENT is null then 'missing remboursement id'
        when DT_REMBOURSEMENT is null then 'missing remboursement date'
        when ID_PRET is null then 'missing pret id'
        when rn > 1 then 'deduplicate key'
    end as rejected_reason
from {{ ref('stg_remboursement_deduplicated') }}
where rn > 1
   or ID_REMBOURSEMENT is null
   or DT_REMBOURSEMENT is null
   or ID_PRET is null
