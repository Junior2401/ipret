{{
    config(
        materialized='incremental',
        unique_key='rejection_id'
    )
}}
select
    {{ generate_surrogate_key(['ID_EMPRUNTEUR', 'LB_NOM_EMPRUNTEUR', 'LB_PRENOM_EMPRUNTEUR', 'rn']) }} as rejection_id,
    ID_EMPRUNTEUR,
    LB_CIVILITE_EMPRUNTEUR,
    LB_NOM_EMPRUNTEUR,
    LB_PRENOM_EMPRUNTEUR,
    DT_NAISSANCE_EMPRUNTEUR,
    LB_EMAIL_EMPRUNTEUR,
    CD_POSTAL_EMPRUNTEUR,
    CD_TYPE_EMPRUNTEUR,
    CD_STATUT_EMPRUNTEUR,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    case
        when cd_postal_emprunteur is null then 'missing code postal'
        when cd_type_emprunteur is null then 'missing type emprunteur'
        when cd_statut_emprunteur is null then 'missing statut emprunteur'
        when rn > 1 then 'deduplicate key'
    end as rejected_reason
from {{ ref('stg_emprunteur_deduplicated') }}
where rn > 1
   or ID_EMPRUNTEUR is null
   or LB_NOM_EMPRUNTEUR is null
   or LB_PRENOM_EMPRUNTEUR is null
