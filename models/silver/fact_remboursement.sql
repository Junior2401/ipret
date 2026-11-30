with join_remboursement as (
    select
        r.id_remboursement,
        r.id_pret,
        ca.id_dim_calendar,
        mr.id_dim_mode_remboursement,
        fp.id_dim_emprunteur,
        fp.id_dim_type_pret,
        fp.id_dim_statut_pret,
        fp.id_dim_periodicite_remboursement,
        r.mt_rembourse,
        r.mt_capital_paye,
        r.mt_interet_paye
    from {{ ref('stg_remboursement') }} r
    left outer join {{ ref('dim_calendar') }} ca
        on r.dt_remboursement = ca.dt_calendar
    left outer join {{ ref('dim_mode_remboursement') }} mr
        on r.cd_mode_remboursement = mr.cd_mode_remboursement
    left outer join {{ ref('fact_pret') }} fp
        on r.id_pret = fp.id_pret
)
select
    id_remboursement,
    id_pret,
    id_dim_calendar,
    id_dim_mode_remboursement,
    id_dim_emprunteur,
    id_dim_type_pret,
    id_dim_statut_pret,
    id_dim_periodicite_remboursement,
    mt_rembourse,
    mt_capital_paye,
    mt_interet_paye,
    1 as remboursement_count
from join_remboursement
where id_dim_calendar is not null
  and id_dim_mode_remboursement is not null
  and id_dim_emprunteur is not null