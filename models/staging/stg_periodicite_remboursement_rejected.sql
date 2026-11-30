{{
    config(
        materialized='incremental',
        unique_key='rejection_id'
    )
}}
select
    {{ generate_surrogate_key(['CD_PERIODICITE_REMBOURSEMENT', 'LB_PERIODICITE_REMBOURSEMENT', 'rn']) }} as rejection_id,
    CD_PERIODICITE_REMBOURSEMENT,
    LB_PERIODICITE_REMBOURSEMENT,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    case
        when CD_PERIODICITE_REMBOURSEMENT is null then 'missing periodicite remboursement code'
        when LB_PERIODICITE_REMBOURSEMENT is null then 'missing periodicite remboursement libelle'
        when rn > 1 then 'deduplicate key'
    end as rejected_reason
from {{ ref('stg_periodicite_remboursement_deduplicated') }}
where rn > 1
   or CD_PERIODICITE_REMBOURSEMENT is null
   or LB_PERIODICITE_REMBOURSEMENT is null
