{{
    config(
        materialized='incremental',
        unique_key='rejection_id'
    )
}}
select
    {{ generate_surrogate_key(['ID_PRET', 'DT_PRET', 'ID_EMPRUNTEUR', 'rn']) }} as rejection_id,
    ID_PRET,
    DT_PRET,
    MT_PRET,
    NB_DUREE_REMBOURSEMENT,
    TX_INTERET_PRET,
    CD_TYPE_PRET,
    ID_EMPRUNTEUR,
    CD_STATUT_PRET,
    CD_PERIODICITE_REMBOURSEMENT,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    case
        when ID_PRET is null then 'missing pret id'
        when DT_PRET is null then 'missing pret date'
        when ID_EMPRUNTEUR is null then 'missing emprunteur id'
        when rn > 1 then 'deduplicate key'
    end as rejected_reason
from {{ ref('stg_pret_deduplicated') }}
where rn > 1
   or ID_PRET is null
   or DT_PRET is null
   or ID_EMPRUNTEUR is null
