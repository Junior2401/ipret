{{
    config(
        materialized='incremental',
        unique_key='rejection_id'
    )
}}
select
    {{ generate_surrogate_key(['CD_STATUT_PRET', 'LB_STATUT_PRET', 'rn']) }} as rejection_id,
    CD_STATUT_PRET,
    LB_STATUT_PRET,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    case
        when CD_STATUT_PRET is null then 'missing statut pret code'
        when LB_STATUT_PRET is null then 'missing statut pret libelle'
        when rn > 1 then 'deduplicate key'
    end as rejected_reason
from {{ ref('stg_statut_pret_deduplicated') }}
where rn > 1
   or CD_STATUT_PRET is null
   or LB_STATUT_PRET is null
