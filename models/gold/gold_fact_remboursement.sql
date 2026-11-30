{{ config(alias='fact_remboursement') }}

select
    r.id_remboursement,
    r.id_pret,
    r.id_dim_calendar as id_dim_calendar_remboursement,
    p.id_dim_calendar as id_dim_calendar_pret,
    r.id_dim_mode_remboursement,
    r.id_dim_emprunteur,
    r.id_dim_type_pret,
    r.id_dim_statut_pret,
    r.id_dim_periodicite_remboursement,
    r.mt_rembourse,
    r.mt_capital_paye,
    r.mt_interet_paye,
    r.remboursement_count
from {{ ref('fact_remboursement') }} r
inner join {{ ref('fact_pret') }} p
    on r.id_pret = p.id_pret