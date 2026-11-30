{{ config(alias='fact_pret') }}

select
    id_pret,
    id_dim_calendar,
    id_dim_emprunteur,
    is_emprunteur_version_fallback,
    id_dim_type_pret,
    id_dim_statut_pret,
    id_dim_periodicite_remboursement,
    mt_pret,
    nb_duree_remboursement,
    tx_interet_pret,
    pret_count
from {{ ref('fact_pret') }}